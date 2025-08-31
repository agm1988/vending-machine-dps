require_relative 'product'
require_relative 'coin'
require_relative 'inventory'
require_relative 'transaction'
require_relative 'logger'
require_relative 'config_loader'

class VendingMachine
  attr_reader :inventory, :current_transaction

  def initialize(inventory = nil)
    logger.info("Vending machine initializing")

    @inventory = inventory || default_inventory
    @current_transaction = nil
    @inserted_coins = []

    logger.info("Vending machine initialized successfully",
                { products_count: @inventory.products.size,
                  coin_types: @inventory.coins.size })
  end

  def display_products
    logger.debug("Displaying products")
    puts "\nAvailable Products:"
    puts "------------------"
    @inventory.products.each do |product|
      status = product.available? ? "In stock: #{product.quantity}" : "OUT OF STOCK"
      puts "#{product.name} - $#{'%.2f' % product.price} (#{status})"
    end
    puts ""
  end

  def display_coins
    logger.debug("Displaying coins")
    puts "\nAccepted Coins:"
    puts "---------------"
    @inventory.coins.each do |coin|
      puts "$#{'%.2f' % coin.value} - Available: #{coin.quantity}"
    end
    puts ""
  end

  def select_product(product_name)
    logger.info("Product selection requested", { product_name: product_name })

    product = @inventory.find_product(product_name)
    if product.nil?
      logger.warn("Product selection failed: Product not found", { product_name: product_name })
      puts "Product not found: #{product_name}"
      return false
    end

    @current_transaction = Transaction.new(product, @inserted_coins.dup, @inventory.coins)
    result = @current_transaction.execute

    if result.success?
      complete_transaction
    else
      puts result.message
      return_coins if result.message.include?("not enough change")
      reset_transaction
    end

    logger.info("Product selection completed", { success: result.success?, product: product_name })
    result.success?
  end

  def insert_coin(value, quantity = 1)
    logger.info("Coin insertion requested", { value: value, quantity: quantity })

    coin = @inventory.find_coin(value)
    if coin.nil?
      logger.warn("Coin insertion failed: Invalid coin", { value: value })
      puts "Invalid coin: $#{'%.2f' % value}"
      return false
    end

    existing_coin = @inserted_coins.find { |c| c.value == value }
    if existing_coin
      existing_coin.increase_quantity(quantity)
    else
      @inserted_coins << Coin.new(value, quantity)
    end

    logger.info("Coin inserted successfully", { value: value, quantity: quantity })
    puts "Inserted: $#{'%.2f' % value} x#{quantity}"
    display_inserted_amount
    true
  end

  def return_coins
    amount = total_inserted
    logger.info("Returning coins", { amount: amount })
    puts "Returning coins: $#{'%.2f' % amount}"
    @inserted_coins = []
  end

  def reset_transaction
    logger.debug("Resetting transaction")
    @current_transaction = nil
    @inserted_coins = [] unless @current_transaction&.success?
  end

  def total_inserted
    @inserted_coins.sum { |coin| coin.value * coin.quantity }
  end

  def reload_inventory(products_file: nil, coins_file: nil)
    logger.info("Reloading inventory")

    if products_file || coins_file
      products = products_file ? ConfigLoader.load_products(products_file) : @inventory.products
      coins = coins_file ? ConfigLoader.load_coins(coins_file) : @inventory.coins
      @inventory = Inventory.new(products, coins)
    else
      @inventory = default_inventory
    end

    logger.info("Inventory reloaded successfully")
  end

  private

  def default_inventory
    logger.debug("Loading default inventory")
    ConfigLoader.load_inventory
  end

  def display_inserted_amount
    amount = total_inserted
    logger.debug("Displaying inserted amount", { amount: amount })
    puts "Total inserted: $#{'%.2f' % amount}"
  end

  def complete_transaction
    logger.info("Completing transaction in UI")
    puts @current_transaction.message
    unless @current_transaction.change_coins.empty?
      puts "Change returned:"
      @current_transaction.change_coins.each do |coin|
        puts "  $#{'%.2f' % coin.value} x#{coin.quantity}"
      end
    end
    reset_transaction
  end
end
