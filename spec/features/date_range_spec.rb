# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Date range filter', type: :feature, opensearch: true do
  before(:each) do
    @old_paper = FactoryBot.create(:paper, name: 'Alter Beschluss',
                                           published_at: '2018-05-10 10:00:00')
    @mid_paper = FactoryBot.create(:paper, name: 'Mittlerer Beschluss',
                                           published_at: '2021-12-31 23:30:00')
    @new_paper = FactoryBot.create(:paper, name: 'Neuer Beschluss',
                                           published_at: '2022-11-20 10:00:00')
    Paper.__opensearch__.refresh_index!
  end

  scenario 'Search form has date range fields' do
    visit search_path
    expect(page).to have_field('paper_search_published_at_from', type: 'date')
    expect(page).to have_field('paper_search_published_at_to', type: 'date')
  end

  scenario 'Filtering by date range includes the whole "to" day' do
    visit search_path(params: { paper_search: { query: 'Beschluss',
                                                published_at_from: '2019-01-01',
                                                published_at_to: '2021-12-31' } })
    expect(page).to have_content('1 Dokument in der Datenbank')
    expect(page).to have_content(@mid_paper.name)
    expect(page).not_to have_content(@old_paper.name)
    expect(page).not_to have_content(@new_paper.name)
  end

  scenario 'Filtering by date from only' do
    visit search_path(params: { paper_search: { query: 'Beschluss',
                                                published_at_from: '2022-01-01' } })
    expect(page).to have_content('1 Dokument in der Datenbank')
    expect(page).to have_content(@new_paper.name)
    expect(page).not_to have_content(@old_paper.name)
    expect(page).not_to have_content(@mid_paper.name)
  end

  scenario 'Filtering by date to only' do
    visit search_path(params: { paper_search: { query: 'Beschluss',
                                                published_at_to: '2019-12-31' } })
    expect(page).to have_content('1 Dokument in der Datenbank')
    expect(page).to have_content(@old_paper.name)
    expect(page).not_to have_content(@mid_paper.name)
    expect(page).not_to have_content(@new_paper.name)
  end
end
