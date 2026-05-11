# Unit tests for refund model
RSpec.describe Refund do

  before(:each) do
    empty_database
    @tracking_id = "RA745752500UK"
    @refund_amount = 99.0
    
    @customer = add_test_customer_to_db(id: 1)
    @order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
    @refund = add_test_refund_to_db(order_id: @order.OrderID,
     customer_id: @customer.CustomerID,
      tracking_id: @tracking_id,
      refund_amount: @refund_amount,
      reason: "reason",
      refund_status: "status")
  end


  # Test validation
  describe "Testing RefundID_exists method" do

    context "When refund_id input exists (valid)" do
      it "returns true" do
        expect(Refund.Reid_existsfundID_exists?(@refund.RefundID)).to eq(true)
      end
    end

   context "When refund_id input is an empty string (invalid)" do
      it "returns false" do
        expect(Refund.RefundID_exists?("")).to eq(false)
      end
    end

    context "When a refund_id input does not exist (invalid)" do
      it "returns false" do
        expect(Refund.RefundID_exists?(1234567)).to eq(false)
      end
    end

    context "When an input is a string (invalid)" do
      it "returns false" do
        expect(Refund.RefundID_exists?("test")).to eq(false)
      end
    end

    context "When an input is nil (invalid)" do
      it "returns false" do
        expect(Refund.RefundID_exists?(nil)).to eq(false)
      end
    end

  end


  # Testing load method
  describe "Testing load method" do

    context "When only a password is given" do
      it "Correctly sets the refund amount" do
        @refund.load("RefundAmount" => "12.0")
        expect(@refund.RefundAmount).to eq(12.0)
      end
    end

    context "When a reason input is given" do
      it "Correctly sets the reason" do
        @refund.load("Reason" => "Damaged")
        expect(@refund.Reason).to eq("Damaged")
      end
    end

    context "When a reason input is given with whitespace" do
      it "Correctly sets the reason and remove head and tail whitespaces" do
        @refund.load("Reason" => " Damaged ")
        expect(@refund.Reason).to eq("Damaged")
      end
    end

    context "When a refund status input is given" do
      it "Correctly sets the refund status" do
        @refund.load("RefundStatus" => "Refunded")
        expect(@refund.RefundStatus).to eq("Refunded")
      end
    end

    context "When a tracking id input is given" do
      it "Correctly sets the tracking id" do
        @refund.load("ExternalTrackID" => "123ABC")
        expect(@refund.ExternalTrackID).to eq("123ABC")
      end
    end

    context "When a one attribute changes" do
      it "Should not change any other attributes" do
        @refund.load("RefundStatus" => "Refunded")
        expect(@refund.ExternalTrackID).to eq("RA745752500UK")
      end
    end

    context "When an input is nil" do
      it "returns false and should not change any fields" do
        expect(@refund.load(nil)).to eq(false)
        expect(@refund.OrderID).to eq(@order.OrderID)
        expect(@refund.CustomerID).to eq(@customer.CustomerID)
        expect(@refund.ExternalTrackID).to eq(@tracking_id)
        expect(@refund.RefundAmount).to eq(@refund_amount)
        expect(@refund.Reason).to eq("reason")
        expect(@refund.RefundStatus).to eq("status")
      end
    end

    context "When input is empty" do
      it "returns false" do
        expect(@refund.load("")).to eq(false)
      end
    end
    
  end
end
