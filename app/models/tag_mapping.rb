# frozen_string_literal: true

# Mapping einer Tag-Variante auf einen kanonischen Tag.
# Kuriert die LLM-generierten Tags, analog zu OriginatorMapping.
class TagMapping < ActiveRecord::Base
  validates :variant, presence: true, uniqueness: true
  validates :canonical, presence: true

  before_validation :strip_fields
  after_save -> { self.class.reset_cache! }
  after_destroy -> { self.class.reset_cache! }

  def self.apply(tags)
    mappings = cached_mappings
    Array(tags).map { |tag| mappings[tag]&.canonical || tag }
  end

  def self.tag_counts
    counts = Hash.new(0)
    Paper.pluck(:tags).each do |tags|
      tags = JSON.parse(tags) if tags.is_a?(String)
      Array(tags).each { |tag| counts[tag] += 1 }
    end
    counts.sort_by { |_, count| -count }
  end

  def self.cached_mappings
    @cached_mappings ||= all.index_by(&:variant)
  end

  def self.reset_cache!
    @cached_mappings = nil
  end

  private

  def strip_fields
    self.variant = variant.to_s.strip
    self.canonical = canonical.to_s.strip
  end
end
