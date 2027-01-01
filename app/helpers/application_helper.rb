# frozen_string_literal: true

module ApplicationHelper
  # Admin-Bereich nur verlinken, wenn er zugänglich ist:
  # mit hinterlegten Credentials oder außerhalb von Production.
  def admin_area_available?
    (ENV['ADMIN_USERNAME'].present? && ENV['ADMIN_PASSWORD'].present?) || !Rails.env.production?
  end
end
