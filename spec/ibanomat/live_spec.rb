require 'spec_helper'

# Calls the real web service. Run it with: LIVE=1 bundle exec rspec
RSpec.describe Ibanomat, :live do
  before { WebMock.allow_net_connect! }
  after { WebMock.disable_net_connect! }

  it 'calculates the IBAN with the real web service' do
    result =
      described_class.find bank_code: '37040044',
                           bank_account_number: '532013000'

    expect(result).to include(
      bank_name: 'Commerzbank',
      bic: 'COBADEFFXXX',
      iban: 'DE89370400440532013000',
      return_code: '00',
    )
  end
end
