# frozen_string_literal: true

class OriginatorMapping < ActiveRecord::Base
  validates :variant,   presence: true, uniqueness: true
  validates :canonical, presence: true

  before_validation :strip_fields
  after_save -> { self.class.reset_cache! }
  after_destroy -> { self.class.reset_cache! }

  def self.segments_with_counts
    counts = Hash.new(0)
    Paper.pluck(:originator).each do |originator|
      originator.to_s.split(/\d\.\s/).reject(&:blank?).each do |segment|
        counts[segment.strip] += 1
      end
    end
    counts.sort_by { |_, count| -count }
  end

  def self.apply(segments)
    mappings = cached_mappings
    segments.map { |segment| mappings[segment]&.canonical || segment }
  end

  def self.cached_mappings
    @cached_mappings ||= all.index_by(&:variant)
  end

  def self.reset_cache!
    @cached_mappings = nil
  end

  def self.reindex_variant(variant)
    relation = Paper.where('originator LIKE ?', "%#{variant}%")
    total = relation.count
    relation.find_in_batches(batch_size: 100) do |batch|
      body = []
      batch.each do |paper|
        body << { index: { _index: Paper.index_name, _id: paper.id.to_s } }
        body << paper.as_indexed_json
      end
      Paper.__opensearch__.client.bulk(body: body)
    end
    total
  end

  private

  def strip_fields
    self.variant = variant.to_s.strip
    self.canonical = canonical.to_s.strip
  end
end
