# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Paper do
  context 'Validations' do
    it { should validate_presence_of(:name) }
    it { should validate_length_of(:name).is_at_most(1000) }

    it { should validate_presence_of(:url) }
    it { should validate_length_of(:url).is_at_most(1000) }

    context 'URL uniqueness' do
      subject { FactoryBot.build(:paper) }
      it { should validate_uniqueness_of(:url) }
    end

    it 'validate url format sane' do
      expected_error = 'ist keine gültige URL'
      paper = FactoryBot.build(:paper, url: 'wtf')
      expect(paper).not_to be_valid, 'Expected paper to not be valid with invalid URL'
      expect(paper.errors[:url]).not_to be_empty
      expect(paper.errors[:url]).to include(expected_error), "Expected #{paper.errors[:url]} to include \"#{expected_error}\""
    end

    it { should validate_presence_of(:reference) }
    it { should validate_length_of(:reference).is_at_most(100) }

    it { should validate_presence_of(:body) }
    it { should validate_length_of(:body).is_at_most(100) }

    it { should validate_presence_of(:content) }
    it { should validate_length_of(:content).is_at_most(100_000) }

    it { should validate_presence_of(:originator) }
    it { should validate_length_of(:originator).is_at_most(300) }

    it { should validate_presence_of(:paper_type) }
    it { should validate_length_of(:paper_type).is_at_most(50) }

    context 'published_at' do
      it { should validate_presence_of(:published_at) }
      it 'validate date is parseable' do
        expected_error = 'ist kein gültiges Datum'
        paper = FactoryBot.build(:paper, published_at: 'fubar')
        expect(paper).not_to be_valid
        expect(paper.errors[:published_at]).not_to be_empty
        expect(paper.errors[:published_at]).to include(expected_error), "Expected #{paper.errors[:published_at]} to include \"#{expected_error}\""
      end
    end

    it { should validate_length_of(:resolution).is_at_most(30_000) }
  end

  describe '.import_from_json' do
    let(:attributes) do
      {
        'body' => 'Leipzig',
        'content' => 'Lorem ipsum',
        'name' => 'Testvorlage',
        'resolution' => nil,
        'originator' => 'Fraktion DIE LINKE',
        'paper_type' => 'Antrag',
        'published_at' => '2020-04-02',
        'reference' => 'VI-HP-07165',
        'url' => 'https://ratsinfo.leipzig.de/bi/vo020.asp?VOLFDNR=1012177'
      }
    end

    it 'imports new papers' do
      expect { Paper.import_from_json([attributes].to_json) }.to change(Paper, :count).by(1)
    end

    it 'updates the existing paper matched by url' do
      paper = FactoryBot.create(:paper, url: attributes['url'])
      expect { Paper.import_from_json([attributes.merge('name' => 'Neuer Name')].to_json) }
        .not_to change(Paper, :count)
      expect(paper.reload.name).to eq('Neuer Name')
    end

    it 'updates the existing paper with same reference and body but different url' do
      paper = FactoryBot.create(:paper, reference: attributes['reference'], body: attributes['body'])
      expect { Paper.import_from_json([attributes].to_json) }.not_to change(Paper, :count)
      expect(paper.reload.url).to eq(attributes['url'])
    end
  end
end
