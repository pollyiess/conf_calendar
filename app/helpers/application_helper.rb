module ApplicationHelper
  def external_url(url)
    uri = URI.parse(url.to_s)
    uri.is_a?(URI::HTTP) ? uri.to_s : nil
  rescue URI::InvalidURIError
    nil
  end
end
