# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'dataworks_results/_dataworks_result' do
  let(:dataworks_result) do
    DataworksResult.new(
      title: 'Title',
      link: 'http://example.com'
    )
  end

  before do
    render 'dataworks_results/dataworks_result', dataworks_result:
  end

  it 'links to the title' do
    expect(rendered).to have_link('Title', href: 'http://example.com')
  end
end
