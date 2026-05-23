# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Cross-role access control", type: :system do
  let(:tenant)        { create(:core_tenant) }
  let(:customer_user) { create(:core_user, :customer, :with_tenant, tenant: tenant) }
  let(:admin_user)    { create(:core_user, :admin) }
  let(:driver_user)   { create(:core_user, :driver) }

  before { driven_by(:rack_test) }

  before do
    page.driver.header("User-Agent", "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")
  end

  scenario "customer authenticated cannot access /admin/dashboard" do
    sign_in customer_user
    visit admin_dashboard_index_path

    expect(page.status_code).to eq(403)
  end

  scenario "admin authenticated cannot access /customer/dashboard" do
    sign_in admin_user

    visit customer_dashboard_index_path

    expect(page.status_code).to eq(403)
  end

  scenario "driver authenticated cannot access /admin/dashboard" do
    sign_in driver_user
    visit admin_dashboard_index_path

    expect(page.status_code).to eq(403)
  end

  scenario "admin authenticated cannot access /driver/dashboard" do
    sign_in admin_user
    visit driver_dashboard_index_path

    expect(page.status_code).to eq(403)
  end

  scenario "customer authenticated can access /customer/dashboard" do
    sign_in customer_user

    visit customer_dashboard_index_path

    expect(page).to have_current_path(customer_dashboard_index_path)
  end

  scenario "unauthenticated request to /admin/dashboard redirects to login" do
    visit admin_dashboard_index_path

    expect(page).to have_current_path(root_path, ignore_query: true)
  end
end
