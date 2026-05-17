RSpec.describe "Checks if customer help for works as intended" do

  describe "Test account issues" do

    context "When the customer gives the admin an account issue" do
      it "Should give the ticket number and assign the correct queue" do

        visit "/customer-help"
        select("Account Issue", from: "issue_type")
        fill_in("query_text", with: "Test issue")
        click_button "Submit query"

        expect(page).to have_content("Your ticket number is: ")
        expect(page).to have_content("Assigned to: Admin queue")
      end
    end

  end

  describe "Test refund issues" do

    context "When the customer gives the barista a refund issue" do
      it "Should give the ticket number and assign the correct queue" do
        customer = login(account_type: "customer")

        order = add_test_order_to_db(order_id: 1, customer_id: customer.CustomerID)
        item = add_test_item_to_db(category: "Bean", price: 2.5, item_description: "Ethiopian Yirgacheffe 250g", category: "Bean")
        order_item = add_test_order_item_to_db(order_id: order.OrderID, item_id: item.ItemID)

        visit "/customer-help"
        select("Refund Request", from: "issue_type")
        fill_in("related_order_id", with: order.OrderID)
        fill_in("query_text", with: "Test issue")
        click_button "Submit query"

        expect(page).to have_content("Your refund request number is:")
        expect(page).to have_content("Assigned to: Barista queue")
      end
    end

    context "When the customer gives the barista a refund issue with wrong ID" do
      it "Should display correct error message" do
        customer = login(account_type: "customer")
        order = add_test_order_to_db(order_id: 1, customer_id: customer.CustomerID)

        visit "/customer-help"
        select("Refund Request", from: "issue_type")
        fill_in("related_order_id", with: 100)
        fill_in("query_text", with: "Test issue")
        click_button "Submit query"

        expect(page).to have_content("No matching order found for your account.")
      end
    end

    context "When the customer gives the barista a refund issue with no ID" do
      it "Should display correct error message" do
        customer = login(account_type: "customer")
        order = add_test_order_to_db(order_id: 1, customer_id: customer.CustomerID)

        visit "/customer-help"
        select("Refund Request", from: "issue_type")
        fill_in("related_order_id", with: nil)
        fill_in("query_text", with: "Test issue")
        click_button "Submit query"

        expect(page).to have_content("Please enter an order ID for refund requests.")
      end
    end

    context "When the customer gives the barista a refund issue with a drink" do
      it "Should display correct error message" do

        customer = login(account_type: "customer")

        order = add_test_order_to_db(order_id: 1, customer_id: customer.CustomerID)
        item = add_test_item_to_db(coffee_type: "Latte", price: 2.5, category: "Drink")
        order_item = add_test_order_item_to_db(order_id: order.OrderID, item_id: item.ItemID)
        
        visit "/customer-help"
        select("Refund Request", from: "issue_type")
        fill_in("related_order_id", with: order.OrderID)
        fill_in("query_text", with: "Test issue")
        click_button "Submit query"
        
        expect(page).to have_content("Drinks cannot be refunded, only beans are eligible for refunds")
      end
    end

  end

  describe "Test payment issues" do

    context "When the customer gives the barista a payment issue" do
      it "Should give the ticket number and assign the correct queue" do

        visit "/customer-help"
        select("Payment Issue", from: "issue_type")
        fill_in("query_text", with: "Test issue")
        click_button "Submit query"

        expect(page).to have_content("Your ticket number is: ")
        expect(page).to have_content("Assigned to: Admin queue")
      end
    end

  end

end