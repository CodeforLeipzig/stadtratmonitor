# frozen_string_literal: true

module Admin
  class OriginatorMappingsController < ApplicationController
    before_action :authenticate_admin

    def index
      @segments = OriginatorMapping.segments_with_counts
      @mappings = OriginatorMapping.all.index_by(&:variant)
    end

    def normalize
      variant = params[:variant].to_s.strip
      canonical = params[:canonical].to_s.strip
      mapping = OriginatorMapping.find_or_initialize_by(variant: variant)

      if canonical.blank?
        unless mapping.persisted?
          redirect_to admin_originator_mappings_path, alert: 'Kein Mapping vorhanden.'
          return
        end
        mapping.destroy
        message = "Mapping für #{variant} entfernt."
      else
        mapping.canonical = canonical
        unless mapping.save
          redirect_to admin_originator_mappings_path, alert: mapping.errors.full_messages.to_sentence
          return
        end
        message = "Mapping für #{variant} gespeichert."
      end

      begin
        count = OriginatorMapping.reindex_variant(variant)
        redirect_to admin_originator_mappings_path, notice: "#{message} #{count} Papers reindiziert."
      rescue StandardError => e
        redirect_to admin_originator_mappings_path, alert: "#{message} Reindex fehlgeschlagen: #{e.message}"
      end
    end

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
