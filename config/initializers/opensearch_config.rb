config = {
  host: ENV.fetch('OPENSEARCH_URL', 'http://localhost:9200')
}
OpenSearch::Model.client = OpenSearch::Client.new(config)
