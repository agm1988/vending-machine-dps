require 'spec_helper'

RSpec.describe Transaction do
  let(:product) { Product.new("Test", 2.50, 5) }
  let(:coins) { [Coin.new(1.00, 10), Coin.new(0.50, 10), Coin.new(0.25, 10)] }

  describe "#execute" do
    context "with sufficient payment and change" do
      it "completes successfully" do
        inserted = [Coin.new(3.00, 1)]
        transaction = Transaction.new(product, inserted, coins)

        expect(transaction.execute).to be_success
        expect(transaction.change_coins.map(&:value)).to contain_exactly(0.50)
      end
    end

    context "with out of stock product" do
      it "fails with appropriate message" do
        out_of_stock = Product.new("Test", 2.50, 0)
        inserted = [Coin.new(3.00, 1)]
        transaction = Transaction.new(out_of_stock, inserted, coins)

        expect(transaction.execute).not_to be_success
        expect(transaction.message).to include("out of stock")
      end
    end

    context "with insufficient payment" do
      it "fails with appropriate message" do
        inserted = [Coin.new(2.00, 1)]
        transaction = Transaction.new(product, inserted, coins)

        expect(transaction.execute).not_to be_success
        expect(transaction.message).to include("Insufficient payment")
      end
    end
  end
end
