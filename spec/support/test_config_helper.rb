require 'fileutils'
require 'yaml'

module TestConfigHelper
  def create_test_config(products: [], coins: [])
    test_config = {
      'products' => products,
      'coins' => coins
    }

    test_config_file = "tmp_test_config_#{Time.now.to_i}_#{rand(1000)}.yml"
    File.write(test_config_file, test_config.to_yaml)
    test_config_file
  end

  def cleanup_test_config(file_path)
    File.delete(file_path) if File.exist?(file_path)
  end
end

RSpec.configure do |config|
  config.include TestConfigHelper
end
