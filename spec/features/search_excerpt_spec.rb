# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Search excerpt', type: :feature, opensearch: true do
  scenario 'Search hit shows excerpt around the first match in content' do
    FactoryBot.create(:paper, name: 'Neutraler Titel',
                              content: 'Einleitung. Gleichstellung wird hier behandelt. Abschluss.')
    Paper.__opensearch__.refresh_index!
    visit search_path(params: { paper_search: { query: 'Gleichstellung' } })
    expect(page).to have_css('p.excerpt mark', text: 'Gleichstellung')
  end

  scenario 'Search hit matching only the name shows excerpt from the name' do
    FactoryBot.create(:paper, name: 'Gleichstellung im Beirat',
                              content: 'Neutraler Text ohne das Suchwort.')
    Paper.__opensearch__.refresh_index!
    visit search_path(params: { paper_search: { query: 'Gleichstellung' } })
    expect(page).to have_css('p.excerpt mark', text: 'Gleichstellung')
  end

  scenario 'No excerpt without search query' do
    FactoryBot.create(:paper, name: 'Neutraler Titel', content: 'Neutraler Text.')
    Paper.__opensearch__.refresh_index!
    visit search_path
    expect(page).to have_css('li.search-result')
    expect(page).not_to have_css('p.excerpt')
  end
end
