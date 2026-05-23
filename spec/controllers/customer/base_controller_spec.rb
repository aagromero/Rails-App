# frozen_string_literal: true

require "rails_helper"

RSpec.describe Customer::BaseController, type: :controller do
  controller do
    def index
      render plain: "ok"
    end
  end

  let(:tenant)        { instance_double("Core::Tenant", id: 1) }
  let(:customer_user) { instance_double("Core::User", admin?: false, customer?: true,  driver?: false, primary_tenant: tenant) }
  let(:admin_user)    { instance_double("Core::User", admin?: true,  customer?: false, driver?: false, primary_tenant: tenant) }
  let(:driver_user)   { instance_double("Core::User", admin?: false, customer?: false, driver?: true,  primary_tenant: tenant) }

  before { allow(controller).to receive(:require_login) }

  describe "authorize_role!" do
    context "when current_user.customer? is true" do
      before do
        allow(controller).to receive(:current_user).and_return(customer_user)
        allow(controller).to receive(:set_current_tenant)
      end

      it "returns 200" do
        get :index
        expect(response).to have_http_status(:ok)
      end
    end

    context "when current_user is admin" do
      before { allow(controller).to receive(:current_user).and_return(admin_user) }

      it "returns 403 forbidden" do
        get :index
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when current_user is driver" do
      before { allow(controller).to receive(:current_user).and_return(driver_user) }

      it "returns 403 forbidden" do
        get :index
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "set_tenant_from_user" do
    before { allow(controller).to receive(:current_user).and_return(customer_user) }

    context "when user has primary_tenant" do
      it "calls set_current_tenant with the tenant" do
        expect(controller).to receive(:set_current_tenant).with(tenant)
        get :index
      end
    end

    context "when primary_tenant is nil" do
      before { allow(customer_user).to receive(:primary_tenant).and_return(nil) }

      it "redirects to root_path" do
        get :index
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "#current_tenant" do
    before do
      allow(controller).to receive(:current_user).and_return(customer_user)
      allow(controller).to receive(:set_current_tenant)
    end

    it "returns ActsAsTenant.current_tenant" do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(tenant)
      get :index
      expect(controller.send(:current_tenant)).to eq(tenant)
    end
  end
end
