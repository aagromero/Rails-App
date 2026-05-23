# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::BaseController, type: :controller do
  controller do
    def index
      render plain: "ok"
    end
  end

  let(:admin_user)    { instance_double("Core::User", admin?: true,  customer?: false, driver?: false) }
  let(:customer_user) { instance_double("Core::User", admin?: false, customer?: true,  driver?: false) }
  let(:driver_user)   { instance_double("Core::User", admin?: false, customer?: false, driver?: true) }

  describe "authorize_role!" do
    context "when current_user.admin? is true" do
      before do
        allow(controller).to receive(:current_user).and_return(admin_user)
        allow(controller).to receive(:require_login)
      end

      it "returns 200" do
        get :index
        expect(response).to have_http_status(:ok)
      end

      it "renders body 'ok'" do
        get :index
        expect(response.body).to eq("ok")
      end
    end

    context "when current_user is customer" do
      before do
        allow(controller).to receive(:current_user).and_return(customer_user)
        allow(controller).to receive(:require_login)
      end

      it "returns 403 forbidden" do
        get :index
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when current_user is driver" do
      before do
        allow(controller).to receive(:current_user).and_return(driver_user)
        allow(controller).to receive(:require_login)
      end

      it "returns 403 forbidden" do
        get :index
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "layout" do
    before do
      allow(controller).to receive(:current_user).and_return(admin_user)
      allow(controller).to receive(:require_login)
    end

    it "uses the admin layout" do
      expect(controller.class._layout).to eq("admin")
    end
  end
end
