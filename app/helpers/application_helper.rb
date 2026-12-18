# frozen_string_literal: true

module ApplicationHelper
  def application_name
    I18n.t "defaults_search.title_name"
  end

  def organization_name
    I18n.t 'organization_name'
  end

  def page_title
    query = @query.blank? ? "" : truncate(@query, length: 40, separator: ' ', escape: false)
    parts = []
    parts << "#{query} |" unless query.blank?
    parts << " #{application_name} |" unless application_name.blank?
    parts << " #{organization_name}" unless organization_name.blank?

    parts.join
  end

  def visually_hidden_service(service_name)
    tag.span service_name.humanize(capitalize: false), class: 'visually-hidden'
  end

  def enabled_searchers
    @enabled_searchers ||= Settings.enabled_searchers.map do |name|
      Service.new(name)
    end
  end
end
