RSpec.describe "Check if view orders works and allows for correct modification of orders" do

  before(:each) do
    @customer = add_test_customer_to_db(name: "customer1")
    @order1 = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1, order_status: "Shipped")
    login(account_type: "Admin")
    click_link "View Orders"
  end

  context "When there are orders in database (and nothing is searched)" do
    it "Should correctly display order information for all orders" do

      @order2 = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 2, order_status: "Shipped")
      click_on "Search"

      expect(page).to have_content "#{@order1.OrderID}"
      expect(page).to have_content "#{@order2.OrderID}"
      expect(page).to have_content "#{@order1.CustomerID}"
      expect(page).to have_content "#{@order2.CustomerID}"
      expect(page).to have_content "#{@order1.OrderDate}"
      expect(page).to have_content "#{@order2.OrderDate}"
      expect(page).to have_field("TotalCostData", with: @order1.TotalCost)
      expect(page).to have_field("TotalCostData", with: @order2.TotalCost)
      expect(page).to have_select("OrderStatusData", selected: @order1.OrderStatus)
      expect(page).to have_select("OrderStatusData", selected: @order2.OrderStatus)
    end
  end

  context "When a number input in search bar is not in the orderID of an order" do
    it "Shows correct error message for no orders" do
      search_contents = "52"
      fill_in "order_id_field", with: search_contents
      click_on "Search"
      expect(page).to have_content "No orders found with ID #{search_contents}"
    end
  end

  context "When a number input in search bar is the orderID of an order" do
    it "Shows the order" do
      search_contents = "1"
      fill_in "order_id_field", with: search_contents
      click_on "Search"
      expect(page).to have_content "#{@order1.OrderID}"
    end
  end

  context "When the order price is changed and updated" do
    it "Should update the price correctly in the database" do
      click_on "Search"
      fill_in("TotalCostData", with: 12)
      click_on "Update"

      @order1.reload
      expect(@order1.TotalCost).to eq(12)
    end
  end

  context "When the order status is changed and updated" do
    it "Should update the status correctly in the database" do
      click_on "Search"
      select("Completed", from: "OrderStatusData")
      click_on "Update"

      @order1.reload
      expect(@order1.OrderStatus).to eq("Completed")
    end
  end
end
