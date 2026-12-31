# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PaperSearch, type: :model do
  describe 'date range attributes' do
    it 'casts strings to dates' do
      search = PaperSearch.new(published_at_from: '2020-01-01', published_at_to: '2020-12-31')
      expect(search.published_at_from).to eq(Date.new(2020, 1, 1))
      expect(search.published_at_to).to eq(Date.new(2020, 12, 31))
    end

    it 'casts invalid dates to nil' do
      search = PaperSearch.new(published_at_from: 'kein Datum')
      expect(search.published_at_from).to be_nil
    end
  end

  describe '.definition' do
    it 'adds a date range to the post filter' do
      definition = PaperSearch.definition('Antrag',
                                          published_at_from: Date.new(2020, 1, 1),
                                          published_at_to: Date.new(2020, 12, 31))
      expect(definition[:post_filter][:bool][:must]).to include(
        { range: { published_at: { gte: '2020-01-01', lt: '2021-01-01' } } }
      )
    end

    it 'includes the whole "to" day' do
      definition = PaperSearch.definition('Antrag', published_at_to: Date.new(2020, 12, 31))
      expect(definition[:post_filter][:bool][:must]).to include(
        { range: { published_at: { lt: '2021-01-01' } } }
      )
    end

    it 'does not add a range without dates' do
      definition = PaperSearch.definition('Antrag')
      expect(definition[:post_filter][:bool][:must]).to eq([{ match_all: {} }])
    end

    it 'applies the date range to the aggregations' do
      definition = PaperSearch.definition('Antrag', published_at_from: Date.new(2020, 1, 1))
      %i[paper_types originators].each do |aggregation|
        must = definition[:aggregations][aggregation][:filter][:bool][:must]
        expect(must).to include({ range: { published_at: { gte: '2020-01-01' } } })
      end
    end

    it 'requests enough facet buckets to list all values' do
      definition = PaperSearch.definition('Antrag')
      %i[paper_types originators].each do |name|
        terms = definition[:aggregations][name][:aggregations][name][:terms]
        # the terms aggregation defaults to 10 buckets, which hides values
        expect(terms[:size]).to be > 10
      end
    end
  end
end
