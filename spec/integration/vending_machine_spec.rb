require 'spec_helper'
require 'support/test_config_helper'

RSpec.describe VendingMachine do
  include TestConfigHelper

  describe "with custom inventory" do
    it "accepts inventory instance in constructor" do
      products = [Product.new("Test", 1.00, 5)]
      coins = [Coin.new(1.00, 10)]
      inventory = Inventory.new(products, coins)

      machine = VendingMachine.new(inventory)
      expect(machine.inventory.products.size).to eq(1)
      expect(machine.inventory.coins.size).to eq(1)
    end
  end

  describe "coin handling" do
    it "returns coins when insufficient change" do
      products = [Product.new("Test Product", 1.00, 5)]
      coins = [Coin.new(2.00, 0)] # No coins available for change
      inventory = Inventory.new(products, coins)

      machine = VendingMachine.new(inventory)
      machine.insert_coin(2.00, 1)

      # Should fail due to insufficient change
      expect(machine.select_product("Test Product")).to be false
    end
  end
end
