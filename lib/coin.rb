require_relative 'logger'

class Coin
  AVAILABLE = 'AVAILABLE'.freeze
  UNAVAILABLE = 'UNAVAILABLE'.freeze

  include Comparable
  attr_reader :value, :quantity

  def initialize(value, quantity)
    @value = value.to_f
    @quantity = quantity.to_i
    logger.debug("Coin initialized: $#{@value}", coin: to_h)
  end

  def <=>(other)
    @value <=> other.value
  end

  def available?
    available = @quantity > 0
    logger.debug("Coin availability check: $#{@value} - #{available ? AVAILABLE : UNAVAILABLE}")
    available
  end

  def decrease_quantity(amount = 1)
    if available?
      old_quantity = @quantity
      @quantity -= amount
      logger.info("Coin quantity decreased: $#{@value}",
                  { old_quantity: old_quantity, new_quantity: @quantity })
    else
      logger.warn("Attempted to decrease quantity of unavailable coin: $#{@value}")
    end
  end

  def increase_quantity(amount = 1)
    old_quantity = @quantity
    @quantity += amount
    logger.info("Coin quantity increased: $#{@value}",
                { old_quantity: old_quantity, new_quantity: @quantity, amount: amount })
  end

  def to_h
    { value: @value, quantity: @quantity }
  end
end
