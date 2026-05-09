#Unit testing for loyalty model

RSpec.describe Loyalty do

    before(:each) do
        empty_database

        #seed a loyalty and customer row for each test
        @customer = add_test_customer_to_db
        @loyalty = add_test_loyalty_to_db(
            loyalty_id: 1,
            customer_id: @customer.CustomerID,
            discount: 0.00,
            stamp_count: 3
        )

    end

    context "LoyaltyID_exists?" do

        it "returns true for a valid LoyaltyID in the db" do
            expect(Loyalty.LoyaltyID_exists?(1)).to eq(true)
        end

        it "returns false for an unkown ID" do
            expect(Loyalty.LoyaltyID_exists?(654323451)).to eq(false)
        end

        it "returns false for an invalid input" do
            expect(Loyalty.LoyaltyID_exists?(nil)).to eq(false)
        end
    end

    context "load" do

        it "returns false if params are empty/nil" do
            expect(@loyalty.load(nil)).to eq(false)
        end

        it "updates Discount when param is provided" do

            @loyalty.load("Discount" => 5.00)
            expect(@loyalty.Discount).to eq (5.00)
        end

        it "updates StampCount when a param is provided" do

            @loyalty.load("StampCount" => 4)
            expect(@loyalty.StampCount).to eq(4)
        end

        it "preserves existing values when param not provided" do

            #updating one field shouldn't wipe out other fields
            @loyalty.load("StampCount" => 6)
            expect(@loyalty.Discount).to eq(0.00)
        end
    end
end


