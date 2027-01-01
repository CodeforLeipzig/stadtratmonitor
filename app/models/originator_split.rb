# frozen_string_literal: true

# Manuelle Aufteilung eines Segments in mehrere Teile,
# z.B. Komma-Listen, die nicht automatisch zerlegbar sind.
class OriginatorSplit < ActiveRecord::Base
  validates :variant, presence: true, uniqueness: true
  validates :parts, presence: true

  serialize :parts, type: Array, coder: JSON

  before_validation :strip_fields
  after_save -> { self.class.reset_cache! }
  after_destroy -> { self.class.reset_cache! }

  def self.parts_for(variant)
    cached_splits[variant]
  end

  def self.cached_splits
    @cached_splits ||= all.index_by(&:variant).transform_values(&:parts)
  end

  def self.reset_cache!
    @cached_splits = nil
  end

  private

  def strip_fields
    self.variant = variant.to_s.strip
    self.parts = Array(parts).map { |part| part.to_s.strip }.reject(&:blank?)
  end
end
