# Unit tests for helper methods

RSpec.describe "helper methods" do
  describe "Test get_account_type method" do

    context "When a valid customer account is input" do
      it "Should return the string 'customer'" do
        customer = add_test_customer_to_db
        expect(get_account_type(customer)).to eq("customer")
      end
    end

    context "When a valid employee account is input" do
      it "Should return the string 'employee'" do
        employee = add_test_employee_to_db
        expect(get_account_type(employee)).to eq("employee")
      end
    end

  end
end