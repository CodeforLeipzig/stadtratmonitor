#!/usr/bin/env ruby
# frozen_string_literal: true

# Convert Elasticsearch NDJSON dump to input.json format for the Stadtratmonitor app
#
# Usage: ruby convert_dump.rb dump/srm_development_papers.json > converted_input.json

require 'json'

dump_file = ARGV[0] || 'dump/srm_development_papers.json'
output = []

File.foreach(dump_file) do |line|
  line = line.strip
  next if line.empty?

  begin
    record = JSON.parse(line)
    source = record['_source']
    next unless source

    # Convert originator from array to string (Paper model expects string)
    originator = source['originator']
    originator = originator.is_a?(Array) ? originator.join(', ') : originator.to_s

    paper = {
      'body' => source['body'] || 'leipzig',
      'content' => source['content'] || '',
      'name' => source['name'] || '',
      'resolution' => source['resolution'],
      'originator' => originator,
      'paper_type' => source['paper_type'] || '',
      'published_at' => source['published_at'],
      'reference' => source['reference'] || '',
      'url' => source['url'] || ''
    }

    # Skip records with missing required fields
    next if paper['name'].empty? || paper['url'].empty? || paper['reference'].empty?
    next if paper['originator'].empty? || paper['paper_type'].empty?

    output << paper
  rescue JSON::ParserError => e
    warn "Skipping invalid JSON line: #{e.message}"
  end
end

puts JSON.pretty_generate(output)
warn "Converted #{output.size} papers"
