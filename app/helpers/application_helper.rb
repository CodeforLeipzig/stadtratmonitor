# frozen_string_literal: true

module ApplicationHelper
  # Admin-Bereich nur verlinken, wenn er zugänglich ist:
  # mit hinterlegten Credentials oder außerhalb von Production.
  def admin_area_available?
    (ENV['ADMIN_USERNAME'].present? && ENV['ADMIN_PASSWORD'].present?) || !Rails.env.production?
  end

  # Versionierter Pfad für statische Assets aus public/ (Symlink auf app/assets/builds).
  # Der mtime-Parameter sorgt nach Rebuilds für frische Downloads statt Cache-Treffer.
  def public_asset_path(dir, file)
    path = Rails.root.join('public', dir, file)
    version = path.exist? ? path.mtime.to_i : Time.now.to_i
    "/#{dir}/#{file}?v=#{version}"
  end
end
