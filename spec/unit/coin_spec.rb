require 'spec_helper'

RSpec.describe Coin do
  let(:coin) { Coin.new(1.00, 10) }

  describe "#available?" do
    it "returns true when quantity > 0" do
      expect(coin.available?).to be true
    end

    it "returns false when quantity == 0" do
      coin = Coin.new(1.00, 0)
      expect(coin.available?).to be false
    end
  end

  describe "comparison" do
    it "compares coins by value" do
      coin1 = Coin.new(1.00, 5)
      coin2 = Coin.new(0.50, 5)
      expect(coin1 > coin2).to be true
    end
  end
end
