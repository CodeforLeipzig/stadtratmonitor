# frozen_string_literal: true

# Reindiziert per Bulk alle Papers, deren tags den gegebenen Tag-String enthalten.
module TagReindexer
  def self.reindex_variant(variant)
    relation = Paper.where('tags LIKE ?', "%#{variant}%")
    total = relation.count
    relation.find_in_batches(batch_size: 100) do |batch|
      body = []
      batch.each do |paper|
        body << { index: { _index: Paper.index_name, _id: paper.id.to_s } }
        body << paper.as_indexed_json
      end
      Paper.__opensearch__.client.bulk(body: body)
    end
    total
  end
end
