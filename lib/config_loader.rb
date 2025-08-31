require 'yaml'
require_relative 'logger'

class ConfigLoader
  def self.load_products(file_path = 'config/products.yml')
    logger.info("Loading products from file", { file_path: file_path })

    unless File.exist?(file_path)
      logger.error("Products file not found", { file_path: file_path })
      raise "Products file not found: #{file_path}"
    end

    config = YAML.load_file(file_path)

    products = config.map do |product_data|
      Product.new(product_data['name'], product_data['price'], product_data['quantity'])
    end

    logger.info("Products loaded successfully", { products_count: products.size })
    products

  rescue => e
    logger.error("Failed to load products",
                 { file_path: file_path, error: e.message, backtrace: e.backtrace })
    raise
  end

  def self.load_coins(file_path = 'config/coins.yml')
    logger.info("Loading coins from file", { file_path: file_path })

    unless File.exist?(file_path)
      logger.error("Coins file not found", { file_path: file_path })
      raise "Coins file not found: #{file_path}"
    end

    config = YAML.load_file(file_path)

    coins = config.map do |coin_data|
      Coin.new(coin_data['value'], coin_data['quantity'])
    end

    logger.info("Coins loaded successfully", { coins_count: coins.size })
    coins

  rescue => e
    logger.error("Failed to load coins",
                 { file_path: file_path, error: e.message, backtrace: e.backtrace })
    raise
  end

  def self.load_inventory(products_file = 'config/products.yml', coins_file = 'config/coins.yml')
    logger.info("Loading inventory from files",
                { products_file: products_file, coins_file: coins_file })

    products = load_products(products_file)
    coins = load_coins(coins_file)

    Inventory.new(products, coins)
  end
end
