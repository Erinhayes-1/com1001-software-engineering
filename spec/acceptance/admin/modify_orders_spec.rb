RSpec.describe "Check if view orders works and allows for correct modification of orders" do

  before(:each) do
    @customer = add_test_customer_to_db(name: "customer1")
    @order1 = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 1)
    @order2 = add_test_order_to_db(customer_id: @customer.CustomerID, order_id: 2)
    visit "/admin-dashboard"
    click_link "View Orders"
  end

  context "When there are orders in database (and nothing is searched)" do
    it "Should correctly display order information for all orders" do
      click_on "Search"
      expect(page).to have_content "#{@order1.OrderID}"
      expect(page).to have_content "#{@order2.OrderID}"
      expect(page).to have_content "#{@order1.CustomerID}"
      expect(page).to have_content "#{@order2.CustomerID}"
      expect(page).to have_content "#{@order1.OrderDate}"
      expect(page).to have_content "#{@order2.OrderDate}"
      expect(page).to have_field("TotalCostData", with: @order1.TotalCost)
      expect(page).to have_field("TotalCostData", with: @order2.TotalCost)
      # expect(page).to have_select("OrderStatusData", selected: @order1.OrderStatus)
      # expect(page).to have_select("OrderStatusData", selected: @order2.OrderStatus)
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
end
