# Unit tests for refund model
RSpec.describe Refund do

  before(:each) do
    empty_database
    @customer = add_test_customer_to_db(id: 1)
    @order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
    @refund = add_test_refund_to_db(order_id: @order.OrderID, customer_id: @customer.CustomerID)
  end

  # Test validation
  describe "Testing RefundID_exists method" do

    context "When refund_id input ID exists" do
      it "returns true" do
        expect(Refund.RefundID_exists?(@refund.RefundID)).to eq(true)
      end
    end

    context "When a refund_id input ID does not exist" do
      it "returns false" do
        expect(Refund.RefundID_exists?(1234567)).to eq(false)
      end
    end

    context "When an input is a string" do
      it "returns false" do
        expect(Refund.RefundID_exists?("test")).to eq(false)
      end
    end

    context "When an input is nil" do
      it "returns false" do
        expect(Refund.RefundID_exists?(nil)).to eq(false)
      end
    end

  end
end
