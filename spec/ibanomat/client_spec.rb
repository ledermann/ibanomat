require 'spec_helper'

RSpec.describe Ibanomat do
  describe '.find' do
    subject(:result) do
      described_class.find bank_code: '37040044',
                           bank_account_number: '0532013000'
    end

    let(:request_body) do
      { bankCode: '37040044', bankAccountNumber: '0532013000' }.to_json
    end

    def stub_service
      stub_request(:post, Ibanomat::URL).with(
        body: request_body,
        headers: {
          'Content-Type' => 'application/json',
        },
      )
    end

    context 'when the IBAN can be calculated' do
      before do
        stub_service.to_return(
          status: 201,
          body: {
            iban: 'DE89370400440532013000',
            bankCode: '37040044',
            bic: 'COBADEFFXXX',
            bankAccountNumber: '0532013000',
            instituteName: 'Commerzbank',
            returnCode: '00',
            message: 'Berechnung erfolgreich',
            success: true,
          }.to_json,
        )
      end

      it 'returns the result' do
        expect(result).to eq(
          bank_name: 'Commerzbank',
          bic: 'COBADEFFXXX',
          iban: 'DE89370400440532013000',
          bank_code: '37040044',
          bank_account_number: '0532013000',
          return_code: '00',
          message: 'Berechnung erfolgreich',
        )
      end
    end

    context 'when the IBAN can not be calculated' do
      before do
        stub_service.to_return(
          status: 200,
          body: {
            bankCode: '37040044',
            bankAccountNumber: '0532013000',
            returnCode: '10',
            message: 'Fehlerhafte Bankleitzahl',
            success: false,
          }.to_json,
        )
      end

      it 'returns the error code and message' do
        expect(result).to include(
          iban: nil,
          return_code: '10',
          message: 'Fehlerhafte Bankleitzahl',
        )
      end
    end

    context 'when the web service is not found' do
      before { stub_service.to_return(status: 404) }

      it 'raises ResourceNotFoundError' do
        expect { result }.to raise_error(Ibanomat::ResourceNotFoundError)
      end
    end

    context 'when the web service fails' do
      before { stub_service.to_return(status: 500) }

      it 'raises Error with the status code' do
        expect { result }.to raise_error(Ibanomat::Error, /HTTP 500/)
      end
    end

    context 'when the web service returns no JSON' do
      before { stub_service.to_return(status: 200, body: '<html></html>') }

      it 'raises Error' do
        expect { result }.to raise_error(Ibanomat::Error, /invalid JSON/)
      end
    end

    context 'when the web service does not respond' do
      before { stub_service.to_timeout }

      it 'raises a timeout error' do
        expect { result }.to raise_error(Timeout::Error)
      end
    end

    context 'with invalid options' do
      it 'raises ArgumentError for a non-Hash' do
        expect { described_class.find('foo') }.to raise_error(ArgumentError)
      end

      it 'raises ArgumentError for a missing bank code' do
        expect {
          described_class.find(bank_account_number: '0532013000')
        }.to raise_error(ArgumentError, /bank_code/)
      end

      it 'raises ArgumentError for a blank bank account number' do
        expect {
          described_class.find(bank_code: '37040044', bank_account_number: ' ')
        }.to raise_error(ArgumentError, /bank_account_number/)
      end
    end
  end
end
