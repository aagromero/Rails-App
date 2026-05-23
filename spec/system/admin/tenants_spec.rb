require "rails_helper"

RSpec.describe "Admin::Tenants", type: :system do
  let!(:admin) { create(:core_user, email: "admin@kodim.tech", password: "password123", scope: :admin) }

  before do
    visit new_authentication_session_path
    fill_in "Email", with: "admin@kodim.tech"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"
  end

  scenario "admin creates a tenant via modal", js: true do
    visit admin_tenants_path

    click_link "Nuevo cliente"

    expect(page).to have_css("dialog.ui-modal[open]")
    within("dialog.ui-modal") do
      expect(page).to have_css(".admin-modal-form")
      expect(page).to have_css(".admin-modal-form__fields")
      fill_in "Nombre", with: "Acme Restaurants"
      fill_in "Slug", with: "acme-restaurants"
      select "Restaurant", from: "Industria"
      select "Pro", from: "Tier"
      check "Kalendar"
      click_button "Crear cliente"
    end

    expect(page).to have_text("acme-restaurants")
    expect(page).to have_text("Pro")
  end

  scenario "admin sees validation errors in creation modal", js: true do
    visit admin_tenants_path

    click_link "Nuevo cliente"

    within("dialog.ui-modal") do
      fill_in "Nombre", with: ""
      click_button "Crear cliente"

      expect(page).to have_css(".admin-modal-form__errors")
    end
  end

  scenario "admin edits tenant tier via modal", js: true do
    create(:core_tenant, name: "Editable", slug: "editable", tier: :starter)

    visit admin_tenants_path

    within("tr", text: "editable") do
      find("summary.ui-datatable__action-menu-btn").click
      find("a", text: "Editar").trigger("click")
    end

    expect(page).to have_css("dialog.ui-modal[open]")
    within("dialog.ui-modal", text: "Editar cliente") do
      select "Enterprise", from: "Tier"
      click_button "Guardar cambios"
    end

    expect(Core::Tenant.find_by(slug: "editable").tier).to eq("enterprise")
  end

  scenario "admin deactivates a tenant", js: true do
    create(:core_tenant, name: "Deact Inc", slug: "deact", status: :active)

    visit admin_tenants_path

    within("tr", text: "deact") do
      find("summary.ui-datatable__action-menu-btn").click
      accept_confirm { click_on "Desactivar" }
    end

    expect(page).to have_current_path(admin_tenants_path)
    expect(Core::Tenant.find_by(slug: "deact")).to be_inactive
  end

  scenario "admin opens action menu with a single tenant row", js: true do
    create(:core_tenant, name: "Solo Inc", slug: "solo", status: :active)

    visit admin_tenants_path

    within("tr", text: "solo") do
      find("summary.ui-datatable__action-menu-btn").click
      expect(page).to have_css(".ui-datatable__action-menu", visible: :visible)
      expect(page).to have_link("Editar")
      expect(page).to have_link("Desactivar")
    end
  end

  scenario "admin searches tenant by name", js: true do
    create(:core_tenant, name: "Target Co",  slug: "target")
    create(:core_tenant, name: "Other Co",   slug: "other")
    visit admin_tenants_path

    fill_in "query[name_or_slug_cont]", with: "target"
    find("[data-testid='search-submit']").trigger("click")

    expect(page).to have_text("target")
    expect(page).not_to have_text("other")
  end

  scenario "admin sees show page with user list" do
    tenant = create(:core_tenant, name: "Showable", slug: "showable")
    user   = create(:core_user, email: "owner@showable.com", scope: :customer)
    create(:core_tenant_user, tenant: tenant, user: user, role: :owner)

    visit admin_tenant_path(tenant)

    expect(page).to have_text("Showable")
    expect(page).to have_text("owner@showable.com")
  end
end
