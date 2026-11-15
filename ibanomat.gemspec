require_relative 'lib/ibanomat/version'

Gem::Specification.new do |spec|
  spec.name = 'ibanomat'
  spec.version = Ibanomat::VERSION
  spec.authors = ['Georg Ledermann']
  spec.email = ['georg@ledermann.dev']
  spec.description = 'Germany only: Bankleitzahl & Kontonummer => IBAN'
  spec.summary =
    'Wrapper for a web service to calculate the IBAN of german bank account numbers'
  spec.homepage = 'https://github.com/ledermann/ibanomat'
  spec.license = 'MIT'

  spec.metadata = {
    'source_code_uri' => spec.homepage,
    'changelog_uri' => "#{spec.homepage}/releases",
    'rubygems_mfa_required' => 'true',
  }

  spec.files = Dir['lib/**/*.rb', 'LICENSE', 'README.md']
  spec.require_paths = ['lib']

  spec.required_ruby_version = '>= 3.3'
end
