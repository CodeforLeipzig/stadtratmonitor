# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'RSS feed', type: :request, opensearch: true do
  it 'serves the current search as RSS feed' do
    get '/rss', params: { paper_search: { query: 'leipzig' } }
    expect(response).to have_http_status(:success)
    expect(response.media_type).to eq('application/rss+xml')
  end

  it 'respects the search criteria of the feed' do
    FactoryBot.create(:paper, name: 'Rahmenvereinbarung', paper_type: 'Beschlussvorlage')
    FactoryBot.create(:paper, name: 'Anderes Dokument', paper_type: 'Antrag')
    Paper.__opensearch__.refresh_index!
    get '/rss', params: { paper_search: { paper_type: 'Antrag' } }
    expect(response).to have_http_status(:success)
    expect(response.media_type).to eq('application/rss+xml')
    expect(response.body).to include('Anderes Dokument')
    expect(response.body).not_to include('Rahmenvereinbarung')
  end
end
