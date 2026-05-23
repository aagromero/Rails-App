require "rails_helper"

RSpec.describe "Admin::Tenant detail", type: :system do
  let!(:admin)  { create(:core_user, email: "admin@kodim.tech", password: "password123", scope: :admin) }
  let!(:tenant) { create(:core_tenant, name: "Kodim", slug: "kodim", tier: :starter) }

  before do
    visit new_authentication_session_path
    fill_in "Email", with: "admin@kodim.tech"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"
  end

  scenario "renders polished tenant detail layout" do
    visit admin_tenant_path(tenant)

    expect(page).to have_css("[data-testid='tenant-show-hero']", text: "Kodim")
    expect(page).to have_link("Clientes", href: admin_tenants_path)
    expect(page).to have_link("Editar")
    expect(page).to have_css("[data-testid='tenant-plan-badge']", text: "Starter")
    expect(page).to have_css("[data-testid='tenant-status-badge']")
    expect(page).to have_css("[data-testid='tenant-info-section']")
    expect(page).to have_css("[data-testid='tenant-modules-section']")

    within("[data-testid='tenant-info-section']") do
      expect(page).to have_text("NOMBRE")
      expect(page).to have_text("Kodim")
      expect(page).to have_text("SLUG")
      expect(page).to have_text("kodim")
      expect(page).to have_text("PLAN")
      expect(page).to have_text("Starter · $25/mes")
    end

    within("[data-testid='tenant-modules-section']") do
      expect(page).to have_text("Módulos")
      expect(page).to have_css("[data-testid='module-kalendar']")
      expect(page).to have_css("[data-testid='module-katalog']")
    end
  end

  scenario "admin toggles Kalendar module off and it persists", js: true do
    tenant.update!(kalendar_enabled: true)

    visit admin_tenant_path(tenant)

    within("[data-testid='module-kalendar']") do
      find(".admin-tenant-show__toggle-label").click
    end

    expect(page).to have_css("[data-testid='module-kalendar'] [data-testid='module-badge']", text: "Inactivo", wait: 5)
    expect(tenant.reload.kalendar_enabled).to eq(false)
  end
end
