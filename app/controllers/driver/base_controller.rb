# frozen_string_literal: true

module Driver
  class BaseController < ApplicationController
    layout "driver"

    before_action :require_login
    before_action :authorize_role!

    private

    def authorize_role!
      head :forbidden unless current_user.driver?
    end
  end
end
