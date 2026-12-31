# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Reference grouping', type: :feature, opensearch: true do
  def get_linkname(paper)
    date = I18n.l(paper.published_at.to_date)
    originator = (if paper.originator.is_a?(Array)
                    paper.originator.join(', ')
                  else
                    paper.originator
                  end)
    "#{date}: #{paper.paper_type} von #{originator}"
  end

  scenario 'Papers with common reference id but different prefix are not grouped' do
    main_paper = FactoryBot.create(:paper, published_at: '2016-12-19T19:00:00',
                                           name: 'Opendata als default', reference: 'VI-0815')
    new_paper = FactoryBot.create(:paper, published_at: '2016-12-23T12:00:00',
                                          name: 'Opendata als optional', reference: 'VI-0815-NF-01')
    FactoryBot.create(:paper, published_at: '2016-12-23T12:00:00',
                              name: 'Opendata andere Sitzungsperiode', reference: 'VII-0815-ÄA-01')
    FactoryBot.create(:paper, published_at: '2016-12-23T12:00:00',
                              name: 'Opendata ohne Prefix', reference: '-0815-NF-01-ÄA-01')
    Paper.__opensearch__.refresh_index!
    visit search_path(params: { paper_search: { query: 'default' } })
    expect(page).to have_content('1 Dokument in der Datenbank')
    result_entry = page.find('li.search-result', match: :first)
    expect(result_entry).to have_content(main_paper.name)

    result_subentries = result_entry.find('ul').all('li')
    expect(result_subentries.count).to eq(2)
    expect(result_subentries[0]).to have_link(get_linkname(new_paper), href: new_paper.url)
    expect(result_subentries[1]).to have_link(get_linkname(main_paper), href: main_paper.url)
  end

  scenario 'Papers of different paper types but same period and id are not grouped' do
    main_paper = FactoryBot.create(:paper, published_at: '2022-05-11T10:00:00',
                                           name: 'Opendata als default', reference: 'VII-A-07179')
    new_paper = FactoryBot.create(:paper, published_at: '2022-09-30T10:00:00',
                                          name: 'Opendata als optional', reference: 'VII-A-07179-NF-02')
    FactoryBot.create(:paper, published_at: '2022-07-19T10:00:00',
                              name: 'Opendata anderer Typ', reference: 'VII-DS-07179')
    Paper.__opensearch__.refresh_index!
    visit search_path(params: { paper_search: { query: 'default' } })
    expect(page).to have_content('1 Dokument in der Datenbank')
    result_entry = page.find('li.search-result', match: :first)
    expect(result_entry).to have_content(main_paper.name)

    result_subentries = result_entry.find('ul').all('li')
    expect(result_subentries.count).to eq(2)
    expect(result_subentries[0]).to have_link(get_linkname(new_paper), href: new_paper.url)
    expect(result_subentries[1]).to have_link(get_linkname(main_paper), href: main_paper.url)
  end

  scenario 'Papers without prefix are grouped by reference stem' do
    main_paper = FactoryBot.create(:paper, published_at: '2016-12-19T19:00:00',
                                           name: 'Opendata als default', reference: '-0815-NF-01')
    new_paper = FactoryBot.create(:paper, published_at: '2016-12-23T12:00:00',
                                          name: 'Opendata als optional', reference: '-0815-NF-01-ÄA-01')
    FactoryBot.create(:paper, published_at: '2016-12-23T12:00:00',
                              name: 'Opendata mit Prefix', reference: 'VI-0815')
    Paper.__opensearch__.refresh_index!
    visit search_path(params: { paper_search: { query: 'default' } })
    expect(page).to have_content('1 Dokument in der Datenbank')
    result_entry = page.find('li.search-result', match: :first)
    expect(result_entry).to have_content(main_paper.name)

    result_subentries = result_entry.find('ul').all('li')
    expect(result_subentries.count).to eq(2)
    expect(result_subentries[0]).to have_link(get_linkname(new_paper), href: new_paper.url)
    expect(result_subentries[1]).to have_link(get_linkname(main_paper), href: main_paper.url)
  end

  scenario 'Referenced papers link to external sites' do
    paper = FactoryBot.create(:paper, name: 'Opendata als default', reference: 'VIII-DS-00055')
    Paper.__opensearch__.refresh_index!
    visit search_path(params: { paper_search: { query: 'default' } })
    result_entry = page.find('li.search-result', match: :first)

    result_subentries = result_entry.find('ul').all('li')
    expect(result_subentries.count).to eq(1)
    expect(result_subentries[0]).to have_link(
      'LFK',
      href: "https://ratsinfo.leipzigfuersklima.de/vorlage/#{paper.reference}/"
    )
    expect(result_subentries[0]).to have_link(
      'SRW',
      href: "https://ungeschneuer.github.io/StadtratWatch-Leipzig/suche/?q=#{paper.reference}"
    )
  end
end
