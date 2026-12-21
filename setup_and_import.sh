#!/bin/bash
# Setup and import script for Stadtratmonitor
# Run this on your host system

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

echo "=== Step 1: Convert Elasticsearch dump to input.json format ==="
ruby convert_dump.rb dump/srm_development_papers.json > converted_input.json
echo "Converted $(jq length converted_input.json 2>/dev/null || echo '?' ) papers"

echo ""
echo "=== Step 2: Start OpenSearch ==="
docker-compose up -d opensearch

echo "Waiting for OpenSearch to be ready..."
for i in {1..30}; do
  if curl -s http://localhost:9215/_cluster/health > /dev/null 2>&1; then
    echo "OpenSearch is ready"
    break
  fi
  echo "  Attempt $i/30: OpenSearch not ready yet, waiting..."
  sleep 5
done

echo ""
echo "=== Step 3: Start the web app ==="
docker-compose up -d web

echo "Waiting for Rails app to be ready..."
sleep 5

echo ""
echo "=== Step 4: Setup database ==="
docker exec stadtratmonitor-web sh -c "cd /app && bundle exec rake db:setup"

echo ""
echo "=== Step 5: Import converted data ==="
docker cp converted_input.json stadtratmonitor-web:/app/converted_input.json
docker exec stadtratmonitor-web sh -c "cd /app && bundle exec rails runner 'Paper.import_from_json(File.read(\"converted_input.json\"))'"

echo ""
echo "=== Step 6: Build OpenSearch index ==="
docker exec stadtratmonitor-web sh -c "cd /app && bundle exec rake index:rebuild"

echo ""
echo "=== Done ==="
echo "App running at: http://localhost:3000"
echo "OpenSearch at: http://localhost:9215"
echo "OpenSearch Dashboards at: http://localhost:5601"
