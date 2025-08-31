require_relative 'logger'

class Transaction
  attr_reader :product, :inserted_coins, :change_coins, :status, :message

  def initialize(product, inserted_coins, coin_inventory)
    @product = product
    @inserted_coins = inserted_coins
    @coin_inventory = coin_inventory
    @change_coins = []
    @status = :pending
    @message = ""

    logger.info("Transaction initialized",
                { product: product.to_h,
                  inserted_amount: total_inserted,
                  inserted_coins: inserted_coins.map(&:to_h) })
  end

  def execute
    logger.info("Transaction execution started")

    return handle_out_of_stock unless product.available?
    return handle_insufficient_payment if total_inserted < product.price

    change_amount = (total_inserted - product.price).round(2)

    if change_amount > 0
      handle_change(change_amount)
    else
      complete_transaction
    end
  end

  def success?
    success = @status == :success
    logger.debug("Transaction success check: #{success}")
    success
  end

  private

  def total_inserted
    @total_inserted ||= @inserted_coins.sum { |coin| coin.value * coin.quantity }.round(2)
  end

  def handle_out_of_stock
    @status = :failed
    @message = "Sorry, #{product.name} is out of stock."
    logger.error("Transaction failed: Product out of stock", product: product.to_h)
    self
  end

  def handle_insufficient_payment
    @status = :failed
    required_more = (product.price - total_inserted).round(2)
    @message = "Insufficient payment. Please insert $#{'%.2f' % required_more} more."
    logger.warn("Transaction failed: Insufficient payment",
                { required: product.price, inserted: total_inserted })
    self
  end

  def handle_change(change_amount)
    logger.info("Calculating change: $#{'%.2f' % change_amount}")

    if can_provide_change?(change_amount)
      calculate_change(change_amount)
      logger.info("Change calculation successful",
                  { change_coins: @change_coins.map(&:to_h) })
      complete_transaction
    else
      handle_insufficient_change
    end
  end

  def can_provide_change?(amount)
    remaining = amount.round(2)
    temp_coins = []

    @coin_inventory.sort_by(&:value).reverse.each do |coin|
      next if coin.value > remaining || !coin.available?

      needed_coins = (remaining / coin.value).to_i
      actual_coins = [needed_coins, coin.quantity].min

      if actual_coins > 0
        temp_coins << { value: coin.value, quantity: actual_coins }
        remaining -= (coin.value * actual_coins)
        remaining = remaining.round(2)
      end

      break if remaining.zero?
    end

    remaining.zero?
  end

  def calculate_change(amount)
    remaining = amount.round(2)
    @change_coins = []

    @coin_inventory.sort_by(&:value).reverse.each do |coin|
      next if coin.value > remaining || !coin.available?

      needed_coins = (remaining / coin.value).to_i
      actual_coins = [needed_coins, coin.quantity].min

      if actual_coins > 0
        @change_coins << Coin.new(coin.value, actual_coins)
        remaining -= (coin.value * actual_coins)
        remaining = remaining.round(2)
        logger.debug("Change coin allocated",
                     { coin_value: coin.value, coins: actual_coins, remaining: remaining })
      end

      break if remaining.zero?
    end
  end

  def complete_transaction
    logger.info("Completing transaction")

    product.decrease_quantity
    update_coin_inventory

    @status = :success
    @message = "Thank you! Enjoy your #{product.name}."

    logger.info("Transaction completed successfully",
                { product: product.to_h, change_coins: @change_coins.map(&:to_h) })
    self
  end

  def update_coin_inventory
    logger.debug("Updating coin inventory")

    @inserted_coins.each do |inserted_coin|
      inventory_coin = @coin_inventory.find { |c| c.value == inserted_coin.value }
      if inventory_coin
        old_quantity = inventory_coin.quantity
        inventory_coin.increase_quantity(inserted_coin.quantity)
        logger.debug("Inserted coins added to inventory",
                     { coin_value: inserted_coin.value,
                       added: inserted_coin.quantity,
                       old_quantity: old_quantity,
                       new_quantity: inventory_coin.quantity })
      end
    end

    @change_coins.each do |change_coin|
      inventory_coin = @coin_inventory.find { |c| c.value == change_coin.value }
      if inventory_coin
        old_quantity = inventory_coin.quantity
        inventory_coin.decrease_quantity(change_coin.quantity)
        logger.debug("Change coins removed from inventory",
                     { coin_value: change_coin.value,
                       removed: change_coin.quantity,
                       old_quantity: old_quantity,
                       new_quantity: inventory_coin.quantity })
      end
    end
  end

  def handle_insufficient_change
    @status = :failed
    @message = "Sorry, not enough change available. Returning your coins."
    logger.error("Transaction failed: Insufficient change",
                 { required_change: (total_inserted - product.price).round(2),
                   available_coins: @coin_inventory.map(&:to_h) })
    self
  end
end
