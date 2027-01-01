# frozen_string_literal: true

class PaperSearch < ActiveRecord::Base
  # Virtual attributes for the date range filter. The paper_searches table has
  # no date columns and the project does not use migrations, so the values are
  # not persisted.
  attribute :published_at_from, :date
  attribute :published_at_to, :date
  attribute :tag, :string

  def to_definition
    options = { paper_type: paper_type, originator: originator, tag: tag, sort_by: sort_by,
                published_at_from: published_at_from, published_at_to: published_at_to }
    PaperSearch.definition(query, options)
  end

  def self.definition(q, options = {})
    date_range = date_range(options)
    filters = post_filter_hash(options, date_range)
    paper_types_filter = aggregation_filter(options, date_range, by: :originator)
    originators_filter = aggregation_filter(options, date_range, by: :paper_type)
    tags_aggregation_filter = tags_filter(options, date_range)

    OpenSearch::DSL::Search.search do
      sort do
        by '_score' if options[:sort_by] == 'score'
        by :published_at, order: 'desc'
      end

      query do
        # search query
        if q.blank?
          match_all
        else
          multi_match do
            query q
            fields %w[name content]
          end
        end
      end

      # apply filter after aggregations
      post_filter filters

      # text excerpt around the first match of each search hit
      highlight do
        pre_tags '<mark>'
        post_tags '</mark>'
        field :content, number_of_fragments: 1, fragment_size: 300
        field :name, number_of_fragments: 1, fragment_size: 300
      end

      aggregation :paper_types do
        filter paper_types_filter do
          aggregation :paper_types do
            terms do
              field 'paper_type'
              # default is 10 buckets; there are more paper types than that
              size 100
            end
          end
        end
      end

      aggregation :originators do
        filter originators_filter do
          aggregation :originators do
            terms do
              field 'originator'
              # default is 10 buckets; there are well over a thousand originators
              size 2000
            end
          end
        end
      end

      aggregation :tags do
        filter tags_aggregation_filter do
          aggregation :tags do
            terms do
              field 'tags'
              size 200
            end
          end
        end
      end
    end.to_hash.merge(track_total_hits: true)
  end

  # Date range of the published_at filter. 'lt' with the day after 'to' includes
  # the whole 'to' day; date-only values match the date mapping of published_at.
  def self.date_range(options)
    range = {}
    if options[:published_at_from].present?
      range[:gte] = options[:published_at_from].to_date.iso8601
    end
    if options[:published_at_to].present?
      range[:lt] = (options[:published_at_to].to_date + 1.day).iso8601
    end
    range
  end

  # Filter applied after the aggregations: respects all active filters and
  # falls back to a match_all catchall when no filter is set.
  def self.post_filter_hash(options, date_range)
    bool = OpenSearch::DSL::Search::Queries::Bool.new
    if options[:paper_type].present?
      bool.must { term paper_type: options[:paper_type] }
    end
    if options[:originator].present?
      bool.must { term originator: options[:originator] }
    end
    if options[:tag].present?
      bool.must { term tags: options[:tag] }
    end
    bool.must { range published_at: date_range } if date_range.present?
    unless options[:paper_type].present? || options[:originator].present? || options[:tag].present? || date_range.present?
      bool.must { match_all }
    end
    bool.to_hash
  end

  # Filter for the tag facet: respects the other active filters and the date
  # range, but not the tag filter itself (so other tags stay selectable).
  def self.tags_filter(options, date_range)
    filter = OpenSearch::DSL::Search::Filters::Bool.new
    filter.must { match_all }
    filter.must { term paper_type: options[:paper_type] } if options[:paper_type].present?
    filter.must { term originator: options[:originator] } if options[:originator].present?
    filter.must { range published_at: date_range } if date_range.present?
    filter.to_hash
  end

  # Filter for a facet aggregation: always respects the date range and the
  # other active filter (paper_types by originator, originators by paper_type).
  def self.aggregation_filter(options, date_range, by:)
    filter = OpenSearch::DSL::Search::Filters::Bool.new
    filter.must { match_all }
    if options[by].present?
      filter.must { term by => options[by] }
    end
    filter.must { range published_at: date_range } if date_range.present?
    filter.to_hash
  end
end
