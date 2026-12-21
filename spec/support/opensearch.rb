# frozen_string_literal: true

RSpec.configure do |config|
  config.before :each, opensearch: true do
    Paper.__opensearch__.create_index!(force: true)
    OpenSearch::Model.client.cluster.health wait_for_status: 'yellow'
  end
end
