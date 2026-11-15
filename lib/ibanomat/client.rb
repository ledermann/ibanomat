require 'net/http'
require 'json'

module Ibanomat
  # Inherits from RuntimeError to stay compatible with older versions
  class Error < RuntimeError
  end

  class ResourceNotFoundError < Error
  end

  URL = 'https://www.sparkasse.de/api/calculations/iban'.freeze
  TIMEOUT = 10

  def self.find(options)
    raise ArgumentError, 'Options must be a Hash!' unless options.is_a?(Hash)

    bank_code = options[:bank_code].to_s.strip
    bank_account_number = options[:bank_account_number].to_s.strip
    raise ArgumentError, 'Option :bank_code is missing!' if bank_code.empty?
    if bank_account_number.empty?
      raise ArgumentError, 'Option :bank_account_number is missing!'
    end

    response =
      request(bankCode: bank_code, bankAccountNumber: bank_account_number)

    case response
    when Net::HTTPSuccess
      parse(response.body)
    when Net::HTTPNotFound
      raise ResourceNotFoundError, "Web service not found: #{URL}"
    else
      raise Error, "Web service returned HTTP #{response.code}"
    end
  end

  def self.request(payload)
    uri = URI(URL)

    Net::HTTP.start(
      uri.host,
      uri.port,
      use_ssl: true,
      open_timeout: TIMEOUT,
      read_timeout: TIMEOUT,
    ) do |http|
      http.post(
        uri.path,
        payload.to_json,
        'Content-Type' => 'application/json',
        'Accept' => 'application/json',
        'User-Agent' => "ibanomat/#{VERSION}",
      )
    end
  end
  private_class_method :request

  def self.parse(body)
    hash = JSON.parse(body)

    {
      bank_name: hash['instituteName'],
      bic: hash['bic'],
      iban: hash['iban'],
      bank_code: hash['bankCode'],
      bank_account_number: hash['bankAccountNumber'],
      return_code: hash['returnCode'],
      message: hash['message'],
    }
  rescue JSON::ParserError
    raise Error, 'Web service returned invalid JSON'
  end
  private_class_method :parse
end
