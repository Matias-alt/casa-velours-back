require "net/http"
require "json"
require "timeout"

class WebpayClient
  class Error < StandardError; end

  INTEGRATION_COMMERCE_CODE = "597055555532"
  INTEGRATION_API_KEY = "579B532A7440BB0C9079DED94D31EA1615BACEB56610332264630D42D0A36B1C"
  INTEGRATION_BASE_URL = "https://webpay3gint.transbank.cl"
  PRODUCTION_BASE_URL = "https://webpay3g.transbank.cl"
  TRANSACTIONS_PATH = "/rswebpaytransaction/api/webpay/v1.2/transactions"

  def initialize
    @environment = ENV.fetch("WEBPAY_ENVIRONMENT", Rails.env.production? ? "production" : "integration")
    @commerce_code = ENV.fetch("WEBPAY_COMMERCE_CODE", default_commerce_code)
    @api_key = ENV.fetch("WEBPAY_API_KEY", default_api_key)
  end

  def create(buy_order:, session_id:, amount:, return_url:)
    post_json(TRANSACTIONS_PATH, {
      buy_order: buy_order,
      session_id: session_id,
      amount: amount,
      return_url: return_url
    })
  end

  def commit(token:)
    put_json("#{TRANSACTIONS_PATH}/#{token}", {})
  end

  private

  attr_reader :environment, :commerce_code, :api_key

  def base_url
    production? ? PRODUCTION_BASE_URL : INTEGRATION_BASE_URL
  end

  def production?
    environment == "production"
  end

  def default_commerce_code
    return INTEGRATION_COMMERCE_CODE unless Rails.env.production?

    raise Error, "WEBPAY_COMMERCE_CODE is required in production"
  end

  def default_api_key
    return INTEGRATION_API_KEY unless Rails.env.production?

    raise Error, "WEBPAY_API_KEY is required in production"
  end

  def post_json(path, payload)
    request_json(Net::HTTP::Post, path, payload)
  end

  def put_json(path, payload)
    request_json(Net::HTTP::Put, path, payload)
  end

  def request_json(request_class, path, payload)
    uri = URI("#{base_url}#{path}")
    request = request_class.new(uri)
    request["Content-Type"] = "application/json"
    request["Tbk-Api-Key-Id"] = commerce_code
    request["Tbk-Api-Key-Secret"] = api_key
    request.body = JSON.generate(payload)

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https", open_timeout: 10, read_timeout: 20) do |http|
      http.request(request)
    end

    parsed_body = response.body.present? ? JSON.parse(response.body) : {}
    return parsed_body if response.is_a?(Net::HTTPSuccess)

    raise Error, parsed_body.fetch("error_message", response.message)
  rescue JSON::ParserError
    raise Error, "Invalid response from Webpay"
  rescue SocketError, Timeout::Error, Errno::ECONNREFUSED => error
    raise Error, error.message
  end
end
