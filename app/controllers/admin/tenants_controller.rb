# frozen_string_literal: true

module Admin
  class TenantsController < Admin::BaseController
    before_action :set_tenant, only: %i[show edit update destroy]
    before_action :ensure_modal_frame_request, only: %i[new edit]

    def index
      @q = Core::Tenant.ransack(params[:query])
      @pagy, @tenants = pagy(@q.result(distinct: true).order(created_at: :desc))
    end

    def show
    end

    def new
      @tenant = Core::Tenant.new
    end

    def create
      @tenant = Core::Tenant.new(permitted_params)

      if Admin::Tenants::Create.new(@tenant).call
        respond_to do |format|
          format.html { redirect_to admin_tenants_path }
          format.turbo_stream
        end
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if Admin::Tenants::Update.new(@tenant, permitted_params.to_h).call
        respond_to do |format|
          format.html { redirect_to admin_tenants_path }
          format.turbo_stream
        end
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      Admin::Tenants::Deactivate.new(@tenant).call
      redirect_to admin_tenants_path
    end

    private

    def set_tenant
      @tenant = Core::Tenant.find(params[:id])
    end

    def permitted_params
      params.require(:core_tenant).permit(
        :name, :slug, :description, :phone, :industry, :tier,
        :kalendar_enabled, :katalog_enabled, :status
      )
    end
  end
end
