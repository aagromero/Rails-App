require "rails_helper"

RSpec.describe Admin::TenantsController, type: :controller do
  let(:current_user) { instance_double("Core::User", id: 1, admin?: true) }

  before do
    allow(controller).to receive(:current_user).and_return(current_user)
    allow(controller).to receive(:require_login)
  end

  describe "GET #index" do
    let(:ransack_result)   { double("Ransack::Search") }
    let(:result_relation)  { double("ActiveRecord::Relation") }
    let(:ordered_relation) { double("ActiveRecord::Relation") }
    let(:pagy_instance)    { instance_double(Pagy::Offset) }

    before do
      allow(Core::Tenant).to receive(:ransack).and_return(ransack_result)
      allow(ransack_result).to receive(:result).with(distinct: true).and_return(result_relation)
      allow(result_relation).to receive(:order).with(created_at: :desc).and_return(ordered_relation)
      allow(controller).to receive(:pagy).with(ordered_relation).and_return([ pagy_instance, [] ])
    end

    it "returns 200" do
      get :index
      expect(response).to have_http_status(:ok)
    end

    it "ransacks Core::Tenant with params[:query]" do
      expect(Core::Tenant).to receive(:ransack).with(nil).and_return(ransack_result)
      get :index
    end
  end

  describe "GET #show" do
    let(:tenant) { instance_double("Core::Tenant", id: 5) }

    before do
      allow(Core::Tenant).to receive(:find).with("5").and_return(tenant)
    end

    it "returns 200" do
      get :show, params: { id: "5" }
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET #new" do
    before { allow(Core::Tenant).to receive(:new).and_return(instance_double("Core::Tenant")) }

    context "with turbo frame request" do
      it "returns 200" do
        @request.headers["Turbo-Frame"] = "modal"
        get :new
        expect(response).to have_http_status(:ok)
      end
    end

    context "without turbo frame request" do
      it "redirects to admin_tenants_path" do
        get :new
        expect(response).to redirect_to(admin_tenants_path)
      end
    end
  end

  describe "POST #create" do
    let(:new_tenant) { instance_double("Core::Tenant", id: 99) }
    let(:service)    { instance_double("Admin::Tenants::Create") }
    let(:params) do
      {
        core_tenant: {
          name: "Acme", slug: "acme", industry: "restaurant",
          tier: "pro", kalendar_enabled: "1", katalog_enabled: "0", status: "active"
        }
      }
    end

    before do
      allow(Core::Tenant).to receive(:new).with(
        hash_including(:name, :slug, :industry, :tier, :kalendar_enabled, :katalog_enabled, :status)
      ).and_return(new_tenant)
      allow(Admin::Tenants::Create).to receive(:new).with(new_tenant).and_return(service)
    end

    context "when service succeeds (HTML)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "redirects to admin_tenants_path" do
        post :create, params: params
        expect(response).to redirect_to(admin_tenants_path)
      end
    end

    context "when service succeeds (Turbo Stream)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "responds with turbo stream" do
        post :create, params: params, as: :turbo_stream
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end
    end

    context "when service fails" do
      before { allow(service).to receive(:call).and_return(false) }

      it "renders :new with 422" do
        post :create, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "GET #edit" do
    let(:target) { instance_double("Core::Tenant", id: 5) }

    before { allow(Core::Tenant).to receive(:find).with("5").and_return(target) }

    context "with turbo frame request" do
      it "returns 200" do
        @request.headers["Turbo-Frame"] = "modal"
        get :edit, params: { id: "5" }
        expect(response).to have_http_status(:ok)
      end
    end

    context "without turbo frame request" do
      it "redirects to admin_tenants_path" do
        get :edit, params: { id: "5" }
        expect(response).to redirect_to(admin_tenants_path)
      end
    end
  end

  describe "PATCH #update" do
    let(:target)  { instance_double("Core::Tenant", id: 5) }
    let(:service) { instance_double("Admin::Tenants::Update") }
    let(:params)  { { id: "5", core_tenant: { name: "Acme", tier: "enterprise" } } }

    before do
      allow(Core::Tenant).to receive(:find).with("5").and_return(target)
      allow(Admin::Tenants::Update).to receive(:new).with(
        target,
        hash_including("name" => "Acme", "tier" => "enterprise")
      ).and_return(service)
    end

    context "when service succeeds (HTML)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "redirects to admin_tenants_path" do
        patch :update, params: params
        expect(response).to redirect_to(admin_tenants_path)
      end
    end

    context "when service succeeds (Turbo Stream)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "responds with turbo stream" do
        patch :update, params: params, as: :turbo_stream
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end
    end

    context "when service fails" do
      before { allow(service).to receive(:call).and_return(false) }

      it "renders :edit with 422" do
        patch :update, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    it "does not permit identifier param" do
      allow(Admin::Tenants::Update).to receive(:new).with(target, hash_excluding(:identifier, "identifier")).and_return(service)
      allow(service).to receive(:call).and_return(true)
      patch :update, params: { id: "5", core_tenant: { name: "Acme", identifier: "evil" } }
      expect(Admin::Tenants::Update).to have_received(:new).with(target, hash_excluding(:identifier, "identifier"))
    end
  end

  describe "DELETE #destroy" do
    let(:target)  { instance_double("Core::Tenant", id: 5) }
    let(:service) { instance_double("Admin::Tenants::Deactivate") }

    before do
      allow(Core::Tenant).to receive(:find).with("5").and_return(target)
      allow(Admin::Tenants::Deactivate).to receive(:new).with(target).and_return(service)
      allow(service).to receive(:call).and_return(true)
    end

    it "invokes Admin::Tenants::Deactivate#call" do
      expect(service).to receive(:call).and_return(true)
      delete :destroy, params: { id: "5" }
    end

    it "redirects to admin_tenants_path" do
      delete :destroy, params: { id: "5" }
      expect(response).to redirect_to(admin_tenants_path)
    end
  end
end
