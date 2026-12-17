# frozen_string_literal: true

# Uses the Blacklight JSON API to search DataWorks and then extracts select fields
class DataworksSearchService < AbstractSearchService
  def initialize(**)
    @query_url = Settings.dataworks.api_url.to_s
    @response_class = Response
    super
  end

  class Response < AbstractSearchService::Response
    def total
      json['meta']['pages']['total_count'].to_i
    end

    def results
      json['data'].collect do |doc|
        DataworksResult.new(
          title: doc.dig('attributes', 'title'),
          link: format(Settings.dataworks.fetch_url, id: doc['id'])
        )
      end
    end
  end
end
