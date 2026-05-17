RSpec.describe "When a customer's account is created" do
    context "and they don't have a loyalty number" do
        it "a loyalty number is generated" do
            @customer = add_test_customer_to_db

            login_as_customer(@customer)
            expect(@customer.LoyaltyID)

        end
    end
end