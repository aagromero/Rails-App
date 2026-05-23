# frozen_string_literal: true

module AuthenticationHelper
  def sign_in(user, password: "password")
    visit new_authentication_session_path
    fill_in "Email", with: user.email
    fill_in "Contraseña", with: password
    click_button "Iniciar sesión"
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelper, type: :system
end
