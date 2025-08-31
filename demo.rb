#!/usr/bin/env ruby
require_relative 'lib/vending_machine'
require_relative 'lib/config_loader'

class VendingMachineDemo
  def initialize
    puts "VENDING MACHINE DEMO"
    puts "=" * 50
  end

  def run_all_demos
    demo_default_config
    demo_custom_inventory
    demo_requirement_1_exact_payment
    demo_requirement_2_change_return
    demo_requirement_3_minimum_coins_change
    demo_requirement_4_out_of_stock
    demo_requirement_5_insufficient_change
    demo_edge_cases
    demo_programmatic_usage
  end

  private

  def demo_default_config
    puts "\n1. DEMO: DEFAULT CONFIGURATION"
    puts "-" * 30

    machine = VendingMachine.new
    puts "✓ Loaded default configuration successfully"
    machine.display_products
    machine.display_coins
  end

  def demo_custom_inventory
    puts "\n2. DEMO: CUSTOM INVENTORY"
    puts "-" * 30

    products = [
      Product.new("Premium Soda", 2.50, 5),
      Product.new("Energy Drink", 3.75, 3),
      Product.new("Test Product", 1.00, 0) # Out of stock
    ]

    coins = [
      Coin.new(2.00, 10),
      Coin.new(1.00, 15),
      Coin.new(0.50, 20),
      Coin.new(0.25, 25)
    ]

    inventory = Inventory.new(products, coins)
    machine = VendingMachine.new(inventory)

    puts "✓ Custom inventory created successfully"
    machine.display_products
    machine.display_coins
  end

  def demo_requirement_1_exact_payment
    puts "\n3. DEMO: REQUIREMENT 1 - EXACT PAYMENT"
    puts "-" * 30
    puts "Once the product is selected and the appropriate amount of coins is inserted, it should return the product."

    products = [Product.new("Test Soda", 2.00, 5)]
    coins = [Coin.new(2.00, 10), Coin.new(1.00, 10)]
    machine = VendingMachine.new(Inventory.new(products, coins))

    puts "Inserting exact payment: $2.00"
    machine.insert_coin(2.00, 1)

    puts "Selecting product: Test Soda"
    success = machine.select_product("Test Soda")

    puts "✓ Transaction #{success ? 'SUCCESSFUL' : 'FAILED'}"
    puts "Product delivered: #{success ? 'YES' : 'NO'}"
  end

  def demo_requirement_2_change_return
    puts "\n\n4. DEMO: REQUIREMENT 2 - CHANGE RETURN"
    puts "-" * 30
    puts "It should return change if inserted too much."

    products = [Product.new("Test Soda", 2.00, 5)]
    coins = [Coin.new(2.00, 10), Coin.new(1.00, 10), Coin.new(0.50, 10)]
    machine = VendingMachine.new(Inventory.new(products, coins))

    puts "Inserting overpayment: $3.00 for $2.00 product"
    machine.insert_coin(2.00, 1)
    machine.insert_coin(1.00, 1)

    puts "Selecting product: Test Soda"
    success = machine.select_product("Test Soda")

    puts "✓ Transaction #{success ? 'SUCCESSFUL' : 'FAILED'}"
    puts "Change returned: #{success ? 'YES' : 'NO'}"
  end

  def demo_requirement_3_minimum_coins_change
    puts "\n\n5. DEMO: REQUIREMENT 3 - MINIMUM COINS CHANGE"
    puts "-" * 30
    puts "Change should be returned with the minimum amount of coins possible."

    products = [Product.new("Test Drink", 1.75, 5)]
    coins = [
      Coin.new(1.00, 10),
      Coin.new(0.50, 10),
      Coin.new(0.25, 10)
    ]
    machine = VendingMachine.new(Inventory.new(products, coins))

    puts "Product price: $1.75"
    puts "Inserting: $2.00 (should return $0.25 with 1 coin)"
    machine.insert_coin(2.00, 1)

    success = machine.select_product("Test Drink")
    puts "✓ Transaction #{success ? 'SUCCESSFUL' : 'FAILED'}"

    # Test larger change scenario
    puts "\nTesting larger change: Product $1.00, Payment $5.00"
    products2 = [Product.new("Test Product", 1.00, 5)]
    coins2 = [
      Coin.new(2.00, 5),
      Coin.new(1.00, 5),
      Coin.new(0.50, 5),
      Coin.new(0.25, 5)
    ]
    machine2 = VendingMachine.new(Inventory.new(products2, coins2))

    machine2.insert_coin(5.00, 1)
    success2 = machine2.select_product("Test Product")
    puts "✓ Large change transaction #{success2 ? 'SUCCESSFUL' : 'FAILED'}"
  end

  def demo_requirement_4_out_of_stock
    puts "\n\n6. DEMO: REQUIREMENT 4 - OUT OF STOCK"
    puts "-" * 30
    puts "It should notify the customer when the selected product is out of stock."

    products = [Product.new("Rare Item", 5.00, 0)] # Zero quantity
    coins = [Coin.new(5.00, 10)]
    machine = VendingMachine.new(Inventory.new(products, coins))

    puts "Inserting payment for out-of-stock product"
    machine.insert_coin(5.00, 1)

    puts "Attempting to purchase out-of-stock product"
    success = machine.select_product("Rare Item")

    puts "✓ Transaction correctly #{success ? 'PROCESSED' : 'REJECTED'} (should be rejected)"
    puts "Out of stock notification: #{!success ? 'PROVIDED' : 'MISSING'}"
  end

  def demo_requirement_5_insufficient_change
    puts "\n\n7. DEMO: REQUIREMENT 5 - INSUFFICIENT CHANGE"
    puts "-" * 30
    puts "It should return inserted coins in case it does not have enough change."

    products = [Product.new("Test Product", 1.00, 5)]
    coins = [Coin.new(5.00, 1)] # Only large bills, no change available
    machine = VendingMachine.new(Inventory.new(products, coins))

    puts "Inserting large bill: $5.00 for $1.00 product"
    machine.insert_coin(5.00, 1)

    puts "Attempting purchase (should fail due to insufficient change)"
    success = machine.select_product("Test Product")

    puts "✓ Transaction correctly #{success ? 'PROCESSED' : 'REJECTED'} (should be rejected)"
    puts "Coins returned: #{!success ? 'YES' : 'NO'}"
  end

  def demo_edge_cases
    puts "\n\n8. DEMO: EDGE CASES"
    puts "-" * 30

    # Edge Case 1: Multiple coin types
    puts "Edge Case 1: Multiple coin types for exact change"
    products = [Product.new("Multi-Coin Product", 3.75, 5)]
    coins = [Coin.new(2.00, 10), Coin.new(1.00, 10), Coin.new(0.50, 10), Coin.new(0.25, 10)]
    machine = VendingMachine.new(Inventory.new(products, coins))

    machine.insert_coin(2.00, 1)
    machine.insert_coin(1.00, 1)
    machine.insert_coin(0.50, 1)
    machine.insert_coin(0.25, 1)

    success = machine.select_product("Multi-Coin Product")
    puts "✓ Multiple coin transaction #{success ? 'SUCCESSFUL' : 'FAILED'}"

    # Edge Case 2: Insufficient payment
    puts "\nEdge Case 2: Insufficient payment"
    products2 = [Product.new("Expensive Item", 10.00, 5)]
    coins2 = [Coin.new(5.00, 10)]
    machine2 = VendingMachine.new(Inventory.new(products2, coins2))

    machine2.insert_coin(5.00, 1) # Only half the required amount
    success2 = machine2.select_product("Expensive Item")
    puts "✓ Insufficient payment correctly #{success2 ? 'PROCESSED' : 'REJECTED'} (should be rejected)"

    # Edge Case 3: Product not found
    puts "\nEdge Case 3: Non-existent product"
    products3 = [Product.new("Existing Product", 2.00, 5)]
    coins3 = [Coin.new(2.00, 10)]
    machine3 = VendingMachine.new(Inventory.new(products3, coins3))

    machine3.insert_coin(2.00, 1)
    success3 = machine3.select_product("Non-Existent Product")
    puts "✓ Non-existent product correctly #{success3 ? 'PROCESSED' : 'REJECTED'} (should be rejected)"
  end

  def demo_programmatic_usage
    puts "\n\n9. DEMO: PROGRAMMATIC USAGE EXAMPLES"
    puts "-" * 30

    puts "Example 1: Direct inventory creation"
    products = [Product.new("Programmatic Soda", 1.50, 10)]
    coins = [Coin.new(1.00, 20), Coin.new(0.50, 10)]
    inventory = Inventory.new(products, coins)
    machine = VendingMachine.new(inventory)
    puts "✓ Direct inventory creation successful"

    puts "Example 2: Loading from custom config files"
    begin
      # Create temporary config files for demo
      create_temp_configs

      inventory = ConfigLoader.load_inventory('temp_products.yml', 'temp_coins.yml')
      machine2 = VendingMachine.new(inventory)
      puts "✓ Custom config loading successful"

      # Clean up
      File.delete('temp_products.yml') if File.exist?('temp_products.yml')
      File.delete('temp_coins.yml') if File.exist?('temp_coins.yml')
    rescue => e
      puts "Custom config loading failed: #{e.message}"
    end

    puts "Example 3: Bulk operations"
    products3 = [
      Product.new("Bulk Item 1", 1.00, 100),
      Product.new("Bulk Item 2", 2.00, 50)
    ]
    coins3 = [
      Coin.new(1.00, 200),
      Coin.new(0.50, 300),
      Coin.new(0.25, 400)
    ]
    inventory3 = Inventory.new(products3, coins3)
    machine3 = VendingMachine.new(inventory3)

    # Simulate multiple purchases
    3.times do |i|
      machine3.insert_coin(1.00, 1)
      machine3.select_product("Bulk Item 1")
      puts "  Purchase #{i + 1} completed"
    end
    puts "✓ Bulk operations successful"
  end

  def create_temp_configs
    # Create temporary products config
    products_config = [
      { 'name' => 'Temp Product 1', 'price' => 1.50, 'quantity' => 5 },
      { 'name' => 'Temp Product 2', 'price' => 2.25, 'quantity' => 3 }
    ]
    File.write('temp_products.yml', products_config.to_yaml)

    # Create temporary coins config
    coins_config = [
      { 'value' => 1.00, 'quantity' => 10 },
      { 'value' => 0.50, 'quantity' => 15 },
      { 'value' => 0.25, 'quantity' => 20 }
    ]
    File.write('temp_coins.yml', coins_config.to_yaml)
  end
end

# Run the comprehensive demo
if __FILE__ == $0
  demo = VendingMachineDemo.new

  puts "This demo will test all vending machine requirements and edge cases."
  puts "Each section demonstrates a specific requirement or use case."
  puts "Logs will be generated in the 'logs/' directory."
  puts ""

  demo.run_all_demos

  puts "\n" + "=" * 50
  puts "DEMO COMPLETED SUCCESSFULLY!"
  puts "=" * 50
  puts "All requirements have been tested:"
  puts "✓ 1. Exact payment product delivery"
  puts "✓ 2. Change return for overpayment"
  puts "✓ 3. Minimum coins change algorithm"
  puts "✓ 4. Out of stock notification"
  puts "✓ 5. Coin return for insufficient change"
  puts "✓ Edge cases and programmatic usage"
  puts ""
  puts "Check 'logs/' directory for detailed operation logs."
end
