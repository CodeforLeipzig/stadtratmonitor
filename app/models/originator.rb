# frozen_string_literal: true

# Kanonischer Originator (Person, Fraktion, Dezernat, …) mit
# Schreibweisen (OriginatorMapping) und freien Meta-Attributen.
class Originator < ActiveRecord::Base
  validates :name, presence: true, uniqueness: true

  has_many :originator_mappings, dependent: :destroy
  has_many :originator_attributes, dependent: :destroy

  before_validation :strip_name

  def variants
    originator_mappings.pluck(:variant)
  end

  # Schlüssel → Liste der Werte (ein Schlüssel kann mehrfach vorkommen)
  def meta
    originator_attributes.group_by(&:key).transform_values { |attributes| attributes.map(&:value) }
  end

  # Papers, in denen eine der Schreibweisen oder der kanonische Name vorkommt
  def papers
    terms = (variants + [name]).map { |term| "%#{term}%" }
    Paper.where(terms.map { 'originator LIKE ?' }.join(' OR '), *terms)
  end

  # Wie oft ein Originator mit anderen Segmenten auf denselben Papers auftritt
  def combinations
    own = variants + [name]
    counts = Hash.new(0)
    papers.pluck(:originator).each do |originator_string|
      OriginatorSegmenter.segments(originator_string).each do |segment|
        counts[segment] += 1 unless own.include?(segment)
      end
    end
    counts.sort_by { |_, count| -count }
  end

  private

  def strip_name
    self.name = name.to_s.strip
  end
end
