# frozen_string_literal: true

require "rails_helper"

RSpec.describe Driver::BaseController, type: :controller do
  controller do
    def index
      render plain: "ok"
    end
  end

  let(:driver_user)   { instance_double("Core::User", admin?: false, customer?: false, driver?: true) }
  let(:admin_user)    { instance_double("Core::User", admin?: true,  customer?: false, driver?: false) }
  let(:customer_user) { instance_double("Core::User", admin?: false, customer?: true,  driver?: false) }

  before { allow(controller).to receive(:require_login) }

  describe "authorize_role!" do
    context "when current_user.driver? is true" do
      before { allow(controller).to receive(:current_user).and_return(driver_user) }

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

    context "when current_user is customer" do
      before { allow(controller).to receive(:current_user).and_return(customer_user) }

      it "returns 403 forbidden" do
        get :index
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "layout" do
    before { allow(controller).to receive(:current_user).and_return(driver_user) }

    it "uses the driver layout" do
      expect(controller.class._layout).to eq("driver")
    end
  end
end
