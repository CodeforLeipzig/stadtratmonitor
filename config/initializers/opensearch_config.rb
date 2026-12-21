config = {
  host: ENV.fetch('OPENSEARCH_URL', 'http://localhost:9200')
}
Opensearch::Model.client = Opensearch::Client.new(config)
