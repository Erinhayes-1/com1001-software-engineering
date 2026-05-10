RSpec.describe Customer do

    before(:each) do
        empty_database
        @customer = add_test_customer_to_db
    end

    describe "Testing .signup function" do 
        let(:valid_params) do
            {
                "name" => "TestUser",
                "email" => "TestUser@test.com",
                "password" => "TestUser",
                "allergies" => "Lactose and Nuts"
            }
        end

        context "with valid parameters" do
            it "creates a new customer in the database" do
                expect {
                    @customer.signup(valid_params)
                }.to change(Customer, :count).by(1)
            end
        end
    end
end