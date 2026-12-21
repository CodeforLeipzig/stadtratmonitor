Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # In the development environment your application's code is reloaded on
  # every request. This slows down response time but is perfect for development
  # since you don't have to restart the web server when you make code changes.
  config.enable_reloading = true

  # Do not eager load code on boot.
  config.eager_load = false

  # Show full error reports and disable caching.
  config.consider_all_requests_local = true
  config.action_controller.perform_caching = false

  # Render inline error pages instead of full error reports
  config.action_dispatch.show_exceptions = :rescuable

  # Don't care if the mailer can't send.
  config.action_mailer.raise_delivery_errors = false

  # Print deprecation notices to the Rails logger.
  config.active_support.deprecation = :log

  # Raise an error on page load if there are pending migrations.
  config.active_record.migration_error = :page_load

  # Highlight code that triggered syntax errors in error pages.
  config.action_view.annotate_rendered_view_with_filenames = true

  # Raises error for missing translations
  # config.i18n.raise_on_missing_translations = true

  # Annotate rendered view with file names.
  # config.action_view.annotate_rendered_view_with_filenames = true

  # Uncomment if you wish to use Action Mailer preview paths in development.
  # config.action_mailer.show_previews = true

  # flush stdout in order to get logs in realtime
  $stdout.sync = true

  config.hosts = ENV['APPLICATION_HOST'] || 'localhost'
  config.shared_import_secret = ENV['SHARED_IMPORT_SECRET']
end
