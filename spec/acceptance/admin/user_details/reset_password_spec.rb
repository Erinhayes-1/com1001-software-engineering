RSpec.describe "Tests the ability for admins to reset user passwords" do

  before(:each) do
    login(account_type: "Admin")
  end

  context "When reset password button is pressed for customer" do
    it "Should set the password to 'password' and encrypt it correctly" do
      customer = add_test_customer_to_db(name:"customer1")
      visit "/admin-dashboard"
      click_link "customer1"
      click_link "Reset"
      
      customer.refresh
      expect(customer.authenticate("password")).to be true
    end
  end

  context "When reset password button is pressed for employee" do
    it "Should set the password to 'password' and encrypt it correctly" do
      employee = add_test_employee_to_db(name:"employee1")
      visit "/admin-dashboard"
      click_link "employee1"
      click_link "Reset"

      employee.refresh
      expect(employee.authenticate("password")).to be true
    end
  end
end
