# frozen_string_literal: true

module SearchHelper
  def facet_list(facets)
    return unless facets.present?

    content_tag(:ul) do
      facets.each do |facet|
        concat content_tag(:li,
                           "#{facet.term} (#{facet.count})",
                           class: 'facet')
      end
    end
  end

  def filter_select(builder, name, desc, facets, selected)
    capture do
      concat(builder.label(name, desc, class: 'form-label'))
      concat(
        builder.select(name,
                       options_from_collection_for_select(facets, :term, :term_with_count, selected),
                       { include_blank: true },
                       { onchange: 'this.form.submit();', class: 'form-select',
                         data: { facet_filter: true } })
      )
    end
  end

  # RSS feed of the current search, based on the search criteria (without pagination).
  def rss_search_path(search)
    criteria = search.attributes.slice('query', 'paper_type', 'originator', 'tag', 'sort_by',
                                       'published_at_from', 'published_at_to').compact
    rss_path(paper_search: criteria)
  end
end
