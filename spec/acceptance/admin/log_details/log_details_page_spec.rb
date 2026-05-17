RSpec.describe "Checks if log information correctly shows on logs details page" do
  
  before(:each) do
    @customer = add_test_customer_to_db(name:"customer1")
    @order = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
    login(account_type: "Admin")
    click_link "customer1"
  end
  
  context "When a payment is clicked on from user detail page" do
    it "It displays the correct payment info" do
      payment = add_test_payment_to_db(order_id: @order.OrderID)
      click_link "Payments"
      click_link "Payment: id=#{payment.PaymentID}"

      expect(page).to have_content "Payment status: #{payment.PaymentStatus}"
      expect(page).to have_content "Payment method: #{payment.PaymentMethod}"
      expect(page).to have_content "Shipping id: #{payment.ShippingID}"
      expect(page).to have_content "Store order number: #{payment.StoreOrderNumb}"
      expect(page).to have_content "Order id: #{payment.OrderID}"
    end
  end

  context "When an order is clicked on from user detail page" do
    it "It displays the correct order info" do
      click_link "Orders"
      click_link "Order: id=#{@order.OrderID}"

      expect(page).to have_content "Total cost: £#{@order.TotalCost}"
      expect(page).to have_content "Order date: #{@order.OrderDate.to_date}"
      expect(page).to have_content "Order status: #{@order.OrderStatus}"
      expect(page).to have_content "Order type: #{@order.OrderType}"
      expect(page).to have_content "Tracking id: #{@order.TrackingID}"
    end
  end

  context "When a refund is clicked on from user detail page" do
    it "It displays the correct refund info" do
      refund = add_test_refund_to_db(customer_id: @customer.CustomerID, order_id: @order.OrderID)
      click_link "Refunds"
      click_link "Refund: id=#{refund.RefundID}"

      expect(page).to have_content "Refund amount: £#{refund.RefundAmount}"
      expect(page).to have_content "Refund status: #{refund.RefundStatus}"
      expect(page).to have_content "Refund date: #{refund.RefundDate.to_date}"
      expect(page).to have_content "Customer id: #{refund.CustomerID}"
      expect(page).to have_content "Order id: #{refund.OrderID}"
      expect(page).to have_content "External tracking id: #{refund.ExternalTrackID}"
      expect(page).to have_content "Reason: #{refund.Reason}"
    end
  end
end