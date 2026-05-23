# frozen_string_literal: true

module Customer
  class BaseController < ApplicationController
    set_current_tenant_through_filter

    before_action :require_login
    before_action :authorize_role!
    before_action :set_tenant_from_user

    helper_method :current_tenant

    private

    def authorize_role!
      head :forbidden unless current_user.customer?
    end

    def set_tenant_from_user
      tenant = current_user.primary_tenant
      redirect_to root_path and return if tenant.nil?

      set_current_tenant(tenant)
    end

    def current_tenant
      ActsAsTenant.current_tenant
    end
  end
end
