# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SearchController, type: :controller, opensearch: true do
  describe 'GET #index' do
    it 'returns http success' do
      get :index, params: { paper_search: { query: 'leipzig' } }
      expect(response).to have_http_status(:success)
    end

    it 'assigns @search_definition with default sort order' do
      search = PaperSearch.new(sort_by: 'date')
      get :index, params: { paper_search: { query: 'leipzig' } }
      expect(assigns(:search_definition).attributes).to eq(search.attributes)
    end

    it 'renders the index template' do
      get :index, params: { paper_search: { query: 'leipzig' } }
      expect(response).to render_template(:index)
    end

    it 'returns rss' do
      get :index, params: { paper_search: { query: 'leipzig' } }, format: 'rss'
      expect(response).to have_http_status(:success)
      expect(response).to render_template(:index)
      expect(response.media_type).to eq('application/rss+xml')
    end
  end
end
