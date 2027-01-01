# frozen_string_literal: true

module Admin
  class BaseController < ApplicationController
    before_action :authenticate_admin

    private

    def authenticate_admin
      username = ENV['ADMIN_USERNAME']
      password = ENV['ADMIN_PASSWORD']
      if username.present? && password.present?
        authenticate_or_request_with_http_basic do |user, pass|
          user == username && pass == password
        end
      elsif Rails.env.production?
        head :forbidden
      end
    end
  end
end
