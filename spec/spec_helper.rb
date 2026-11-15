require 'simplecov'
SimpleCov.start do
  enable_coverage :branch
  cover 'lib/**/*.rb'
  # Bundler loads this file via the gemspec before SimpleCov starts
  skip 'lib/ibanomat/version.rb'
  minimum_coverage line: 100, branch: 100
end

require 'ibanomat'
require 'webmock/rspec'

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed

  # Specs tagged with :live call the real web service
  config.filter_run_excluding :live unless ENV['LIVE']
end
