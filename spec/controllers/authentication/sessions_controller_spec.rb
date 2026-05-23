require "rails_helper"

RSpec.describe Authentication::SessionsController, type: :controller do
  let(:tenant) { instance_double("Core::Tenant", id: 1) }
  let(:user) { instance_double("Core::User", id: 1, admin?: false, customer?: true, driver?: false, scope: "customer", primary_tenant: tenant) }

  describe "GET #new" do
    it "returns 200" do
      get :new
      expect(response).to have_http_status(:ok)
    end

    context "when user is already logged in" do
      before do
        allow(controller).to receive(:logged_in?).and_return(true)
        allow(controller).to receive(:current_user).and_return(user)
        allow(controller).to receive(:after_login_path).with(user).and_return(customer_dashboard_index_path)
      end

      it "redirects to after_login_path" do
        get :new
        expect(response).to redirect_to(customer_dashboard_index_path)
      end
    end
  end

  describe "POST #create" do
    let(:service) { instance_double("Authentication::Login") }
    let(:params) { { session: { email: "user@example.com", password: "password123" } } }

    before do
      allow(Authentication::Login).to receive(:new)
        .with("user@example.com", "password123")
        .and_return(service)
    end

    context "when credentials are valid" do
      before do
        allow(service).to receive(:call).and_return(user)
        allow(controller).to receive(:auto_login)
      end

      it "calls auto_login with the user" do
        expect(controller).to receive(:auto_login).with(user)
        post :create, params: params
      end

      it "redirects to customer dashboard" do
        allow(controller).to receive(:auto_login)
        post :create, params: params
        expect(response).to redirect_to(customer_dashboard_index_path)
      end

      context "when user has admin scope" do
        let(:admin_user) { instance_double("Core::User", id: 2, admin?: true, customer?: false, driver?: false, scope: "admin", primary_tenant: nil) }

        before do
          allow(service).to receive(:call).and_return(admin_user)
          allow(controller).to receive(:auto_login)
        end

        it "redirects to admin dashboard" do
          post :create, params: params
          expect(response).to redirect_to(admin_dashboard_index_path)
        end
      end

      context "when user has driver scope" do
        let(:driver_user) { instance_double("Core::User", id: 3, admin?: false, customer?: false, driver?: true, scope: "driver", primary_tenant: nil) }

        before do
          allow(service).to receive(:call).and_return(driver_user)
          allow(controller).to receive(:auto_login)
        end

        it "redirects to driver dashboard" do
          post :create, params: params
          expect(response).to redirect_to(driver_dashboard_index_path)
        end
      end
    end

    context "when credentials are invalid" do
      before { allow(service).to receive(:call).and_return(nil) }

      it "returns unprocessable_entity" do
        post :create, params: params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "sets flash.now alert" do
        post :create, params: params
        expect(flash.now[:alert]).to be_present
      end
    end
  end

  describe "DELETE #destroy" do
    before { allow(controller).to receive(:logout) }

    it "calls logout" do
      expect(controller).to receive(:logout)
      delete :destroy
    end

    it "redirects to login" do
      delete :destroy
      expect(response).to redirect_to(new_authentication_session_path)
    end
  end
end
