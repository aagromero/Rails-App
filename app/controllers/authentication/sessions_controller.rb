module Authentication
  class SessionsController < ApplicationController
    layout "authentication"

    skip_before_action :require_login, raise: false
    before_action -> { redirect_to after_login_path(current_user) if logged_in? }, only: :new
    # TODO: Sorcery brute_force submodule — activar para protección contra fuerza bruta

    def new; end

    def create
      user = Authentication::Login.new(session_params[:email], session_params[:password]).call

      if user
        auto_login(user)
        redirect_to after_login_path(user)
      else
        flash.now[:alert] = "Email o contraseña incorrectos."
        render :new, status: :unprocessable_content
      end
    end

    def destroy
      logout
      redirect_to new_authentication_session_path
    end

    private

    def after_login_path(user)
      case user.scope.to_sym
      when :admin    then admin_dashboard_index_path
      when :customer then customer_dashboard_index_path
      when :driver   then driver_dashboard_index_path
      end
    end

    def session_params
      params.require(:session).permit(:email, :password)
    end
  end
end
