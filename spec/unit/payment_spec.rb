#Unit testing for payment model

RSpec.describe Payment do

    before(:each) do
        empty_database

        #seed an order and payment row
        @customer = add_test_customer_to_db
        @order = add_test_order_to_db(
            order_id: 500, 
            customer_id: @customer.id
        )

        @payment = add_test_payment_to_db(
            payment_id: 1,
            order_id: @order.OrderID
        )
    end

    context "PaymentID_exists?" do

        it "returns true for a valid PaymentID in the db" do
            expect(Payment.PaymentID_exists?(1)).to eq(true)
        end

        it "returns false for an ID not in the db" do
            expect(Payment.PaymentID_exists?(2)).to eq(false)
        end

        it "returns false for an invalid input" do
            expect(Payment.PaymentID_exists?(nil)).to eq(false)
        end
    end

    context "load" do

        it "returns false for invalid params" do
            expect(@payment.load(nil)).to eq(false)
        end

        it "updates StoreOrderNumb when a param is given" do

            @payment.load("StoreOrderNumb" => "UK1231")
            expect(@payment.StoreOrderNumb).to eq("UK1231")
        end

        it "updates ShippingID when a param is given" do

            @payment.load("ShippingID" => 123)
            expect(@payment.ShippingID).to eq (123)
        end

        it "updates PaymentStatus when a param is given" do

            @payment.load("PaymentStatus" => "Pending")
            expect(@payment.PaymentStatus).to eq ("Pending")
        end

        it "updates PaymentMethod when a param is given" do

            @payment.load("PaymentMethod" => "Cash") 
            expect(@payment.PaymentMethod).to eq("Cash")
        end

        it "strips the whitespace from a PaymentStatus" do

            @payment.load("PaymentStatus" => " Pending ")
            expect(@payment.PaymentStatus).to eq("Pending")
        end

        it "strips the whitespace from a PaymentMethod" do

            @payment.load("PaymentMethod" => " Card ")
            expect(@payment.PaymentMethod).to eq("Card")
        end

        it "preserved existing values when param not provided" do

            #updating one field shouldn't change other fields
            @payment.load("PaymentStatus" => "Paid")
            expect(@payment.PaymentMethod).to eq("Card")
        end
    end
end
