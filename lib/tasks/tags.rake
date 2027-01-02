# frozen_string_literal: true

require 'net/http'

namespace :tags do
  desc 'Generiert Tags für Papers ohne Tags über ein lokales LLM (Ollama). ' \
       'LIMIT, TAG_MODEL und OLLAMA_URL sind konfigurierbar.'
  task generate: :environment do
    limit = (ENV['LIMIT'] || 10).to_i
    endpoint = ENV.fetch('OLLAMA_URL', 'http://localhost:11434')
    model = ENV.fetch('TAG_MODEL', 'qwen3.5:9b')
    prompt = <<~PROMPT
      Du bist ein Assistent für kommunale Verwaltungsdokumente in Leipzig.
      Extrahiere die 5 wichtigsten fachlichen Begriffe (Tags) aus dem Text.
      Regeln:
      - Auf Deutsch, prägnant, als Fachbegriffe oder Substantive.
      - Keine Personennamen und keine Meta-Begriffe wie "Vorlage" oder "Beschluss".
      Antworte ausschließlich mit JSON im Format: {"tags": ["Tag 1", "Tag 2", ...]}

      Text:
    PROMPT

    Paper.where("tags = '[]'").limit(limit).find_each do |paper|
      payload = {
        model: model,
        messages: [{ role: 'user', content: "#{prompt}#{paper.content.to_s.truncate(12_000)}" }],
        stream: false,
        format: 'json',
        think: false,
        options: { num_predict: 500 }
      }
      uri = URI("#{endpoint}/api/chat")
      http = Net::HTTP.new(uri.host, uri.port)
      http.read_timeout = 300
      response = http.post(uri.path, payload.to_json, 'Content-Type' => 'application/json')
      result = JSON.parse(JSON.parse(response.body).dig('message', 'content'))
      tags = result.is_a?(Hash) ? result['tags'] : result
      paper.update!(tags: tags)
      puts "#{paper.reference}: #{tags.join(', ')}"
    rescue StandardError => e
      puts "#{paper.reference}: Fehler: #{e.message}"
    end
  end

  desc 'Übernimmt Tags aus einer JSONL-Datei (volf/tags, z.B. von pdf_tags.py) ' \
       'in die Papers und indiziert sie neu. FILE=<pfad-zur-jsonl>.'
  task apply: :environment do
    file = ENV['FILE'] or abort 'Bitte FILE=<pfad-zur-jsonl> setzen.'
    papers_by_volf = Paper.pluck(:id, :url).to_h do |id, url|
      [url[/VOLFDNR=(\d+)/, 1], id]
    end

    File.foreach(file) do |line|
      entry = JSON.parse(line)
      if entry['error']
        puts "#{entry['volf']}: übersprungen (#{entry['error']})"
        next
      end
      paper_id = papers_by_volf[entry['volf']]
      unless paper_id
        puts "#{entry['volf']}: kein Paper gefunden, übersprungen"
        next
      end
      paper = Paper.find(paper_id)
      paper.update!(tags: entry['tags'])
      puts "#{paper.reference}: #{entry['tags'].join(', ')}"
    rescue StandardError => e
      puts "#{entry['volf']}: Fehler: #{e.message}"
    end
  end
end
