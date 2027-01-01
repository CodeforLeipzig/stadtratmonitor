# frozen_string_literal: true

# Zerlegt Originator-Strings in einzelne Segmente:
# Semikolon-getrennte Listen ("A; B") und nummerierte Listen ("1. A 2. B").
# Manuelle Aufteilungen (OriginatorSplit) werden anschließend angewendet.
module OriginatorSegmenter
  def self.segments(originator_string)
    raw_segments(originator_string).flat_map do |segment|
      OriginatorSplit.parts_for(segment) || [segment]
    end
  end

  def self.raw_segments(originator_string)
    originator_string.to_s.split(/;|\d\.\s/).map(&:strip).reject(&:blank?)
  end
end
