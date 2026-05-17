RSpec.describe "Checks if activity logs are correctly displayed on the user detail page" do

  before(:each) do
    empty_database
    @customer = add_test_customer_to_db(name:"customer1")
    @employee = add_test_employee_to_db(name:"employee1")
    login(account_type: "Admin")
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
      payment = add_test_payment_to_db(order_id: order.OrderID)
      click_link "customer1"
      click_link "Payments"
      expect(page).to have_link "Payment: id=#{payment.PaymentID} | Payment Status=#{payment.PaymentStatus}"
    end
  end

  context "Ability to search for payments by id" do
    it "Should display the payment log id on the orders tab" do
      order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
      order1 = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 2)
      order2 = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 3)
      payment = add_test_payment_to_db(order_id: order.OrderID)
      payment1 = add_test_payment_to_db(order_id: order1.OrderID)
      payment2 = add_test_payment_to_db(order_id: order2.OrderID)

      click_link "customer1"
      click_link "Payments"
      fill_in "payment_search_field", with: payment.PaymentID
      click_button "Search"

      puts page.html
      expect(page).to have_link "Payment: id=#{payment.PaymentID}"
      expect(page).to_not have_link "Payment: id=#{payment1.PaymentID}"
      expect(page).to_not have_link "Payment: id=#{payment2.PaymentID}"
    end
  end

  context "When there are refund logs for customer" do
    it "Should display the refund log id on the refunds tab" do
      order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
      refund = add_test_refund_to_db(order_id: order.OrderID, customer_id: @customer.CustomerID)
      click_link "customer1"
      click_link "Refunds"
      expect(page).to have_link "Refund: id=#{refund.RefundID} | Date=#{refund.RefundDate.to_date}"
    end
  end

  context "When the wrong tab is picked (check tab filtering)" do
    it "Should display correct error message" do
      order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
      refund = add_test_refund_to_db(order_id: order.OrderID, customer_id: @customer.CustomerID)
      click_link "customer1"
      click_link "Payments"
      expect(page).to_not have_link "Refund: id=#{refund.RefundID} | Date=#{refund.RefundDate.to_date}"
    end
  end
end