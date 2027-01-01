# frozen_string_literal: true

module Admin
  class TagMappingsController < BaseController
    def index
      @tags = TagMapping.tag_counts
      @mappings = TagMapping.all.index_by(&:variant)
    end

    def normalize
      variant = params[:variant].to_s.strip
      canonical = params[:canonical].to_s.strip
      mapping = TagMapping.find_or_initialize_by(variant: variant)

      if canonical.blank?
        unless mapping.persisted?
          redirect_to admin_tag_mappings_path, alert: 'Kein Mapping vorhanden.'
          return
        end
        mapping.destroy
        message = "Mapping für #{variant} entfernt."
      else
        mapping.canonical = canonical
        unless mapping.save
          redirect_to admin_tag_mappings_path, alert: mapping.errors.full_messages.to_sentence
          return
        end
        message = "Mapping für #{variant} gespeichert."
      end

      reindex_and_redirect(variant, message)
    end

    private

    def reindex_and_redirect(variant, message)
      count = TagReindexer.reindex_variant(variant)
      redirect_to admin_tag_mappings_path, notice: "#{message} #{count} Papers reindiziert."
    rescue StandardError => e
      redirect_to admin_tag_mappings_path, alert: "#{message} Reindex fehlgeschlagen: #{e.message}"
    end
  end
end
