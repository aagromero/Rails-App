# frozen_string_literal: true

module Admin
  class BaseController < ApplicationController
    layout "admin"

    before_action :require_login
    before_action :authorize_role!

    private

    def authorize_role!
      head :forbidden unless current_user.admin?
    end
  end
end
