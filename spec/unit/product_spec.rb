require 'spec_helper'

RSpec.describe Product do
  let(:product) { Product.new("Test", 1.50, 5) }

  describe "#available?" do
    it "returns true when quantity > 0" do
      expect(product.available?).to be true
    end

    it "returns false when quantity == 0" do
      product = Product.new("Test", 1.50, 0)
      expect(product.available?).to be false
    end
  end

  describe "#decrease_quantity" do
    it "decreases quantity by 1" do
      expect { product.decrease_quantity }.to change { product.quantity }.by(-1)
    end

    it "doesn't decrease below 0" do
      product = Product.new("Test", 1.50, 0)
      expect { product.decrease_quantity }.not_to change { product.quantity }
    end
  end
end
