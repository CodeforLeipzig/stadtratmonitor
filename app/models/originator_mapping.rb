# frozen_string_literal: true

class OriginatorMapping < ActiveRecord::Base
  belongs_to :originator

  validates :variant, presence: true, uniqueness: true

  before_validation :strip_variant
  after_save -> { self.class.reset_cache! }
  after_destroy -> { self.class.reset_cache! }

  def self.segments_with_counts
    counts = Hash.new(0)
    Paper.pluck(:originator).each do |originator|
      OriginatorSegmenter.segments(originator).each do |segment|
        counts[segment] += 1
      end
    end
    counts.sort_by { |_, count| -count }
  end

  def self.apply(segments)
    mappings = cached_mappings
    segments.map { |segment| mappings[segment]&.originator&.name || segment }
  end

  def self.cached_mappings
    @cached_mappings ||= includes(:originator).index_by(&:variant)
  end

  def self.reset_cache!
    @cached_mappings = nil
  end

  private

  def strip_variant
    self.variant = variant.to_s.strip
  end
end
