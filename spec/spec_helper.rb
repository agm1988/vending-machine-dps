require 'rspec'

if ENV['ENV'] == 'development' || ENV['ENV'] == 'test'
  require 'pry'
end

require_relative '../lib/vending_machine'
require_relative '../lib/product'
require_relative '../lib/coin'
require_relative '../lib/inventory'
require_relative '../lib/transaction'
require_relative '../lib/logger'
require_relative '../lib/config_loader'

RSpec.configure do |config|
  config.color = true
  config.formatter = :documentation

  config.after(:suite) do
    log_dir = 'logs'
    FileUtils.rm_rf(log_dir) if File.directory?(log_dir)
  end
end
