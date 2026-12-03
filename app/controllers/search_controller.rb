class SearchController < ApplicationController
  allow_browser versions: :modern, block: :handle_outdated_browser

  before_action :check_denylisted_query, only: :show

  rescue_from AbstractSearchService::NoResults, HTTP::TimeoutError, with: :handle_failed_search

  def index
    @query = params_q_scrubbed
    @specialists = Specialist.find(@query)&.first(3)
  end

  def show
    service = Service.new(params[:endpoint])

    result = service.search_service.search(params_q_scrubbed)
    @presenter = SearchPresenter.new(service, result, params_q_scrubbed)

    respond_to do |format|
      format.html
      format.json { render json: { total: @presenter.formatted_total, app_link: @presenter.see_all_link } }
    end
  end

  private

  def handle_failed_search
    @service = Service.new(params[:endpoint])

    respond_to do |format|
      format.html { render 'failed_search', status: :internal_server_error }
      # See https://jsonapi.org/format/#error-objects
      format.json do
        render json: { title: 'Internal Server Error', status: 500, detail: 'An unexpected error occurred' },
               status: :internal_server_error
      end
    end
  end

  # Bots and scrapers have some queries they like to run and we know won't produce useful results. Skip processing
  # them to avoid unnecessary load and query log pollution.
  def check_denylisted_query
    return if params_q_scrubbed.blank?

    raise AbstractSearchService::NoResults if Settings.denylisted_queries.include?(Digest::MD5.hexdigest(params_q_scrubbed))
  end

  def handle_outdated_browser
    return if Rack::Attack.configuration.safelisted?(request)

    render file: Rails.public_path.join('406-unsupported-browser.html'), layout: false, status: :not_acceptable
  end

  def params_q_scrubbed
    return nil if params[:q].blank?

    params.expect(:q).scrub
  end
end
