# frozen_string_literal: true

module Admin
  class OriginatorMappingsController < BaseController
    def index
      @segments = OriginatorMapping.segments_with_counts
      @mappings = OriginatorMapping.all.index_by(&:variant)
      @splits = OriginatorSplit.all.index_by(&:variant)
      @overtake_variant = params[:overtake_variant].to_s
      @overtake_mode = params[:overtake_mode].to_s
      @overtake_value = params[:overtake_value].to_s
    end

    def update
      variant = params[:variant].to_s.strip
      row_index = params[:row_index]

      if params[:prefill].present?
        # Wert ins Feld übernehmen, ohne etwas zu speichern.
        anchor = "row-#{row_index}" if row_index.present?
        if params[:prefill] == 'name'
          value = name_form(variant)
          notice = 'Name umgedreht – bitte Speichern.'
        else
          value = variant
          notice = 'Original-String übernommen – bitte Speichern.'
        end
        redirect_to admin_originator_mappings_path(overtake_variant: variant, overtake_mode: params[:mode],
                                                   overtake_value: value, anchor: anchor), notice: notice
        return
      end

      value = params[:value].to_s.strip
      if params[:mode] == 'split'
        update_split(variant, value)
      else
        update_mapping(variant, value, row_index)
      end
    end

    private

    # "Wurst, Hans" → "Hans Wurst"; ohne Komma unverändert.
    def name_form(variant)
      parts = variant.split(',', 2).map(&:strip)
      parts.size == 2 ? "#{parts[1]} #{parts[0]}" : variant
    end

    def update_mapping(variant, canonical, row_index)
      mapping = OriginatorMapping.find_or_initialize_by(variant: variant)

      if canonical.blank?
        unless mapping.persisted?
          redirect_to admin_originator_mappings_path, alert: 'Kein Mapping vorhanden.'
          return
        end
        mapping.destroy
        message = "Mapping für #{variant} entfernt."
      else
        originator = Originator.find_or_initialize_by(name: canonical)
        unless originator.persisted? || originator.save
          redirect_to admin_originator_mappings_path, alert: originator.errors.full_messages.to_sentence
          return
        end
        mapping.originator = originator
        unless mapping.save
          redirect_to admin_originator_mappings_path, alert: mapping.errors.full_messages.to_sentence
          return
        end
        message = "Mapping für #{variant} gespeichert."
      end

      anchor = "row-#{row_index}" if row_index.present?
      reindex_and_redirect(variant, message, anchor: anchor)
    end

    def update_split(variant, value)
      parts = value.split(/[\n;]/).map(&:strip).reject(&:blank?)
      split = OriginatorSplit.find_or_initialize_by(variant: variant)

      if parts.empty?
        unless split.persisted?
          redirect_to admin_originator_mappings_path, alert: 'Keine Aufteilung vorhanden.'
          return
        end
        split.destroy
        message = "Aufteilung für #{variant} entfernt."
        target = variant
      else
        split.parts = parts
        unless split.save
          redirect_to admin_originator_mappings_path, alert: split.errors.full_messages.to_sentence
          return
        end
        message = "Aufteilung für #{variant} gespeichert: #{parts.join(' + ')} (Teile sind eigene Varianten)."
        target = parts.first
      end

      reindex_and_redirect(variant, message, anchor: row_anchor(target))
    end

    # Anker auf die Zeile des Segments in der aktualisierten Variantenliste.
    def row_anchor(segment)
      index = OriginatorMapping.segments_with_counts.index { |row| row.first == segment }
      index ? "row-#{index}" : nil
    end

    def reindex_and_redirect(variant, message, anchor: nil)
      count = OriginatorReindexer.reindex_variant(variant)
      redirect_to admin_originator_mappings_path(anchor: anchor), notice: "#{message} #{count} Papers reindiziert."
    rescue StandardError => e
      redirect_to admin_originator_mappings_path, alert: "#{message} Reindex fehlgeschlagen: #{e.message}"
    end
  end
end
