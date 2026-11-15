# IBANomat

[![Build Status](https://github.com/ledermann/ibanomat/actions/workflows/ci.yml/badge.svg)](https://github.com/ledermann/ibanomat/actions)
[![Gem Version](https://badge.fury.io/rb/ibanomat.svg)](https://badge.fury.io/rb/ibanomat)

IBANomat is a Ruby wrapper for the [IBAN calculator of the German "Sparkasse"](https://www.sparkasse.de/pk/produkte/konten-und-karten/banking/iban-rechner.html). It calculates the IBAN for a German bank code ("Bankleitzahl") and bank account number ("Kontonummer"). The gem sends the data to the web service of the Sparkasse and returns the result.

Warning: I am not affiliated with the Sparkasse. The web service is not official, and I found no terms of use for it. The Sparkasse can change or remove it at any time. Use this gem at your own risk.

## Requirements

Ruby 3.3 or newer.

## Installation

Add this line to the Gemfile of your application:

```ruby
gem 'ibanomat'
```

Then run:

```sh
bundle install
```

## Usage

```ruby
Ibanomat.find bank_code: '37040044', bank_account_number: '532013000'
# =>
# {
#   bank_name: 'Commerzbank',
#   bic: 'COBADEFFXXX',
#   iban: 'DE89370400440532013000',
#   bank_code: '37040044',
#   bank_account_number: '0532013000',
#   return_code: '00',
#   message: 'Berechnung erfolgreich'
# }
```

If the `return_code` is not `'00'`, the web service cannot calculate the IBAN. In this case, `iban` is `nil` and `message` gives the reason in German.

`Ibanomat.find` raises these errors:

- `ArgumentError` if the bank code or the bank account number is missing.
- `Ibanomat::ResourceNotFoundError` if the web service returns HTTP 404.
- `Ibanomat::Error` if the web service returns another HTTP error or a response that is not JSON.
- `Timeout::Error` if the web service does not answer in 10 seconds.

## Development

```sh
bundle install
bundle exec rspec
```

The default specs do not connect to the network. To test against the real web service, run:

```sh
LIVE=1 bundle exec rspec
```

## Contributing

1. Fork the repository.
2. Create a feature branch: `git checkout -b my-new-feature`
3. Commit your changes: `git commit -am 'Add some feature'`
4. Push the branch: `git push origin my-new-feature`
5. Open a pull request.

## Author

Copyright (c) 2013-2026 Georg Ledermann, released under the MIT license
