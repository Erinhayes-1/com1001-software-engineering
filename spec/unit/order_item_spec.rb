# Unit tests for orderitem model
RSpec.describe OrderItem do

  before(:each) do
    empty_database
    @quantity = 2
    @price = 20.0
    
    @customer = add_test_customer_to_db(id: 1)
    @order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
    @item = add_test_item_to_db()
    @order_item = add_test_order_item_to_db(item_id: @item.ItemID,
     order_id: @order.OrderID, 
     price: @price, 
     quantity: @quantity)
  end

  # Test validation
  describe "Testing exists method" do

    context "When both inputs are nil (invalid)" do
      it "returns false" do
        expect(OrderItem.exists?(nil, nil)).to eq(false)
      end
    end

    context "When one input is valid and one input is nil (invalid)" do
      it "returns false" do
        expect(OrderItem.exists?(@order.OrderID, nil)).to eq(false)
      end
    end

    context "When both inputs are valid id's" do
      it "returns true" do
        expect(OrderItem.exists?(@order.OrderID, @item.ItemID)).to eq(true)
      end
    end

    context "When inputs are strings (invalid)" do
      it "returns false" do
        expect(OrderItem.exists?("test", "test")).to eq(false)
      end
    end

  end


  # Testing load method
  describe "Testing load method" do

    context "When an input is nil" do
      it "returns false and should not change any fields" do
        expect(@order_item.load(nil)).to eq(false)
        expect(@order_item.Quantity).to eq(@quantity)
        expect(@order_item.Price).to eq(@price)
      end
    end

    context "When input is empty" do
      it "returns false" do
        expect(@order_item.load("")).to eq(false)
      end
    end

    context "When a valid quantity input is given" do
      it "Correctly sets the quantity" do
        @order_item.load("Quantity" => "1")
        expect(@order_item.Quantity).to eq(1)
      end
    end

    context "When a valid price input is given" do
      it "Correctly sets the quantity" do
        @order_item.load("Price" => "10.0")
        expect(@order_item.Price).to eq(10)
      end
    end

    context "When a one attribute changes" do
      it "Should not change any other attributes" do
        @order_item.load("Price" => "10.0")
        expect(@order_item.Quantity).to eq(@quantity)
      end
    end

    # context "When an invalid price is given" do
    #   it "Return false" do
    #     @order_item.load("Price" => "Price")
    #     expect(@order_item.Price).to eq(@price)
    #   end
    # end
  end
end