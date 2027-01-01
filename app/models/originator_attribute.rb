# frozen_string_literal: true

# Freies Key-Value-Attribut an einem Originator (z.B. Partei: DIE LINKE).
# Derselbe Schlüssel ist mehrfach mit verschiedenen Werten erlaubt.
class OriginatorAttribute < ActiveRecord::Base
  belongs_to :originator

  validates :key, presence: true
  validates :value, presence: true

  before_validation :strip_fields

  private

  def strip_fields
    self.key = key.to_s.strip
    self.value = value.to_s.strip
  end
end
