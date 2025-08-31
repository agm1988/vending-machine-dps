require_relative 'logger'

class Inventory
  attr_reader :products, :coins

  def initialize(products = [], coins = [])
    @products = products
    @coins = coins.sort_by(&:value).reverse
    logger.info("Inventory initialized", { product_count: @products.size, coin_types: @coins.size })
  end

  def find_product(name)
    product = @products.find { |p| p.name.downcase == name.downcase }
    if product
      logger.debug("Product found: #{name}", product: product.to_h)
    else
      logger.warn("Product not found: #{name}")
    end
    product
  end

  def find_coin(value)
    coin = @coins.find { |c| c.value == value.to_f }
    if coin
      logger.debug("Coin found: $#{value}", coin: coin.to_h)
    else
      logger.warn("Coin not found: $#{value}")
    end
    coin
  end

  def add_product(product)
    @products << product
    logger.info("Product added to inventory", product: product.to_h)
  end

  def add_coin(coin)
    @coins << coin
    logger.info("Coin added to inventory", coin: coin.to_h)
  end

  def to_h
    {
      products: @products.map(&:to_h),
      coins: @coins.map(&:to_h)
    }
  end
end
