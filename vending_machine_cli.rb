#!/usr/bin/env ruby
require_relative 'lib/vending_machine'
require_relative 'lib/config_loader'

class VendingMachineCLI
  def initialize(config_files = {})
    @products_file = config_files[:products] || 'config/products.yml'
    @coins_file = config_files[:coins] || 'config/coins.yml'
    @machine = configure_vending_machine
  end

  def run
    logger.info("Vending Machine CLI starting")
    display_welcome_message

    begin
      main_loop
    rescue Interrupt
      handle_interrupt
    rescue => e
      handle_error(e)
    ensure
      shutdown
    end
  end

  private

  def configure_vending_machine
    logger.info("Configuring vending machine",
                { products_file: @products_file, coins_file: @coins_file })

    begin
      inventory = ConfigLoader.load_inventory(@products_file, @coins_file)
      VendingMachine.new(inventory)
    rescue => e
      logger.error("Failed to configure vending machine",
                   { error: e.message, backtrace: e.backtrace })
      puts "Error: Failed to load configuration. Using default settings."
      VendingMachine.new
    end
  end

  def display_welcome_message
    puts "\n" + "="*50
    puts "       VENDING MACHINE MANAGEMENT SYSTEM"
    puts "="*50
    puts "Configuration loaded:"
    puts "  Products: #{@products_file}"
    puts "  Coins: #{@coins_file}"
    puts "="*50
  end

  def main_loop
    loop do
      display_main_menu
      choice = gets.chomp.downcase

      case choice
      when '1' then operate_machine
      when '2' then manage_inventory
      when '3' then view_status
      when '4' then reload_configuration
      when 'q', 'quit', 'exit' then break
      else
        puts "Invalid choice. Please try again."
      end
    end
  end

  def display_main_menu
    puts "\nMAIN MENU:"
    puts "1. Operate Vending Machine"
    puts "2. Manage Inventory"
    puts "3. View Machine Status"
    puts "4. Reload Configuration"
    puts "q. Quit"
    print "Enter your choice: "
  end

  def operate_machine
    puts "\n" + "="*30
    puts "   VENDING MACHINE OPERATION"
    puts "="*30

    loop do
      display_operation_menu
      choice = gets.chomp.downcase

      case choice
      when '1' then @machine.display_products
      when '2' then @machine.display_coins
      when '3' then insert_coins_interface
      when '4' then select_product_interface
      when '5' then @machine.return_coins
      when '6' then show_current_amount
      when 'b', 'back' then break
      else
        puts "Invalid choice. Please try again."
      end
    end
  end

  def display_operation_menu
    puts "\nOperation Menu:"
    puts "1. Show products"
    puts "2. Show accepted coins"
    puts "3. Insert coins"
    puts "4. Select product"
    puts "5. Return coins"
    puts "6. Show inserted amount"
    puts "b. Back to main menu"
    print "Enter your choice: "
  end

  def manage_inventory
    puts "\n" + "="*30
    puts "   INVENTORY MANAGEMENT"
    puts "="*30
    puts "Inventory management features coming soon!"
  end

  def view_status
    puts "\n" + "="*30
    puts "   MACHINE STATUS"
    puts "="*30
    @machine.display_products
    @machine.display_coins
    puts "Current inserted amount: $#{'%.2f' % @machine.total_inserted}"
  end

  def reload_configuration
    puts "\nReloading configuration..."
    @machine.reload_inventory(products_file: @products_file, coins_file: @coins_file)
    puts "Configuration reloaded successfully!"
  end

  def insert_coins_interface
    puts "Enter coin value (e.g., 1.00, 0.50): "
    value = gets.chomp.to_f
    puts "Enter quantity (default 1): "
    quantity = gets.chomp.to_i
    quantity = 1 if quantity <= 0

    @machine.insert_coin(value, quantity)
  end

  def select_product_interface
    puts "Enter product name: "
    product_name = gets.chomp
    @machine.select_product(product_name)
  end

  def show_current_amount
    puts "Total inserted: $#{'%.2f' % @machine.total_inserted}"
  end

  def handle_interrupt
    puts "\n\nOperation cancelled by user."
    logger.info("CLI interrupted by user")
  end

  def handle_error(error)
    puts "An error occurred: #{error.message}"
    logger.error("CLI encountered error",
                 { error: error.message, backtrace: error.backtrace })
  end

  def shutdown
    logger.info("Vending Machine CLI shutting down")
    VendingMachineLogger.shutdown
    puts "\nThank you for using the Vending Machine Management System!"
  end

  def logger
    VendingMachineLogger.instance
  end
end

if __FILE__ == $0
  config_files = {}

  ARGV.each_with_index do |arg, index|
    case arg
    when '--products'
      config_files[:products] = ARGV[index + 1]
    when '--coins'
      config_files[:coins] = ARGV[index + 1]
    when '--help'
      show_help
      exit
    end
  end

  VendingMachineCLI.new(config_files).run
end

def show_help
  puts <<~HELP
  Vending Machine Management System
  Usage: ruby vending_machine_cli.rb [options]
  
  Options:
    --products FILE    Path to products configuration file
    --coins FILE       Path to coins configuration file
    --help             Show this help message
  
  Examples:
    ruby vending_machine_cli.rb
    ruby vending_machine_cli.rb --products custom_products.yml --coins custom_coins.yml
  HELP
end
