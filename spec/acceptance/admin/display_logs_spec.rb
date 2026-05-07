RSpec.describe "Checks if activity logs are correctly displayed on the user detail page" do

  # Add customer and employee and 
  before(:each) do
    @customer = add_test_customer_to_db(name:"customer1")
    @employee = add_test_employee_to_db(name:"employee1")
    visit "/admin-dashboard"
  end

  context "When there are no logs" do
    it "Should display correct error message" do
      click_link "customer1"
      expect(page).to have_content("No logs to display")
    end
  end

  context "When there are order logs for customer" do
    it "Should display the order log id on the orders tab" do
      order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
      click_link "customer1"
      click_link "Orders"
      expect(page).to have_link "Order: id=#{order.OrderID} | Date=#{order.OrderDate.to_date}"
    end
  end

  context "When there are payment logs for customer" do
    it "Should display the payment log id on the orders tab" do
      order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
      payment = add_test_refund
      click_link "customer1"
      click_link "Orders"
      expect(page).to have_link "Order: id=#{order.OrderID} | Date=#{order.OrderDate.to_date}"
    end
  end
end