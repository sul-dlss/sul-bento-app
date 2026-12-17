# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DataworksSearchService do
  subject(:service) { described_class.new }

  let(:response) do
    Rails.root.join('spec/fixtures/dataworks.json').read
  end

  let(:query) { 'my query' }

  before do
    stub_request(:get, /.*/).to_return(body: response)
  end

  it { expect(service).to be_an described_class }
  it { expect(service.search(query)).to be_an DataworksSearchService::Response }

  describe '#total' do
    it 'returns the total number of hits' do
      expect(service.search(query).total).to eq 941
    end
  end

  describe '#results' do
    it 'returns the relevant metadata from the API' do
      results = service.search(query).results
      expect(results.length).to eq 3
      expect(results.first).to have_attributes(
        title: 'GENEticS of Insulin Sensitivity (GENESIS) Genome Wide Association Study results files',
        link: 'https://dataworks.stanford.edu/catalog/sdr-ck072sq2582'
      )
    end
  end
end
