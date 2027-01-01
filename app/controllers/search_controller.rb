# frozen_string_literal: true

SearchFacet = Struct.new('SearchFacet', :term, :count) do
  def term_with_count
    "#{term} (#{count})"
  end
end

class SearchController < ApplicationController
  def index
    @search_definition = PaperSearch.new(search_params)
    @search_definition.sort_by ||= 'date'

    execute_search
  end

  def show
    @search_definition = PaperSearch.find params[:id]
    execute_search
    render action: 'index'
  end

  private

  def execute_search
    @response = Paper.search(@search_definition.to_definition)
    @papers = @response.page(params[:page]).results
    @highlights = extract_highlights
    @sub = {}
    @papers.each do |paper|
      next if paper.reference.blank?

      stem = reference_stem(paper.reference)
      @sub_search_definition = OpenSearch::DSL::Search.search do
        query do
          bool do
            should { term reference: stem }
            should { wildcard reference: "#{stem}-*" }
          end
        end

        sort do
          by :published_at, order: 'desc'
          by :reference, order: 'desc'
        end
      end
      @sub_papers = Paper.search(@sub_search_definition)
      @sub[paper.reference] = @sub_papers
    end
    @paper_type_facets = extract_facets('paper_types')
    @originator_facets = extract_facets('originators')
    @tag_facets = extract_facets('tags')
  end

  # Text excerpt around the first match of each search hit, keyed by paper id.
  # Prefers the content field and falls back to the name if only the name matched.
  def extract_highlights
    (@response.response.dig('hits', 'hits') || []).each_with_object({}) do |hit, highlights|
      highlight = hit['highlight'] || {}
      fragment = highlight.dig('content', 0) || highlight.dig('name', 0)
      highlights[hit['_id'].to_s] = fragment if fragment.present?
    end
  end

  def search_params
    params.fetch(:paper_search, {}).permit(:query, :paper_type, :originator, :tag, :sort_by,
                                           :published_at_from, :published_at_to)
  end

  # Reference stem of a paper family: everything up to and including the first
  # numeric segment (the paper id), e.g. 'VI-A-01266' for 'VI-A-01266-NF-002'.
  # The id is only unique together with its prefix (Sitzungsperiode), so the
  # family is grouped by stem, not by id alone.
  def reference_stem(reference)
    segments = reference.split('-')
    id_index = segments.index { |segment| segment.match?(/\d/) } || segments.length - 1
    segments[0..id_index].join('-')
  end

  def extract_facets(name)
    @response
      .response['aggregations'][name.to_s][name.to_s]['buckets']
      .map { |m| SearchFacet.new(m['key'], m['doc_count']) }
  end
end
