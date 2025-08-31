require_relative 'logger'

class Product
  AVAILABLE = 'available'.freeze
  OUT_OF_STOCK = 'out-of-stock'.freeze

  attr_reader :name, :price, :quantity

  def initialize(name, price, quantity)
    @name = name
    @price = price
    @quantity = quantity
    logger.debug("Product initialized: #{name}", product: to_h)
  end

  def available?
    available = @quantity > 0
    logger.debug("Product availability check: #{@name} - #{available ? AVAILABLE : OUT_OF_STOCK}")
    available
  end

  def decrease_quantity(amount = 1)
    if available?
      old_quantity = @quantity
      @quantity -= amount
      logger.info("Product quantity decreased: #{@name}",
                  { old_quantity: old_quantity, new_quantity: @quantity })
    else
      logger.warn("Attempted to decrease quantity of #{OUT_OF_STOCK} product: #{@name}")
    end
  end

  def to_h
    { name: @name, price: @price, quantity: @quantity }
  end
end
