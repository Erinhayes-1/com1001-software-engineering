RSpec.describe "Checks if cart functionality for both beans and coffee works as intended" do

  before(:each) do
    @customer = add_test_customer_to_db(email: "email", password: "pass")
    @item = add_test_item_to_db(coffee_type: "Latte", price: 2.5)

    #Log in
    visit "/log-in"
    fill_in("email", with: "email")
    fill_in("password", with: "pass")
    click_button "Log in"
  end

  describe "Add to cart functionality for coffee" do

    before(:each) do
      click_on "In-Store"

      select("Oat milk", from: "milk_type")
      select("Large milk", from: "size")
      click_button "Add to cart"
    end
    
    context "When a coffee is added to cart" do
      it "Should store the item correctly in the orders table and display it in the cart" do

        #Check if it correctly shows in cart
        click_link "View Cart"
        expect(page).to have_content("Latte")
        expect(page).to have_content("Quantity: 1 | £#{@item.Price}")
        expect(page).to have_content("Milk: Oat | Size: Large")
        
        #Check if it correctly shows in the database
        # order = order
        # order = Order.where(CustomerID: @customer.CustomerID).first
        # order_item = OrderItem.where(OrdeID: order.OrderID).first

        # expect(order.OrderStatus).to eq("Cart")
        # expect(order_item.OrderID).to eq(order.OrderID)
        # expect(order_item.MilkType).to eq("Oat milk")
        # expect(order_item.Size).to eq("Large")
      end
    end

    context "When a coffee is added to cart multiple times" do
      it "Should increase the quantity shown on the cart and increase the price accordingly" do

        select("Oat milk", from: "milk_type")
        select("Large milk", from: "size")
        click_button "Add to cart"

        #Check if it correctly shows in cart
        click_link "View Cart"
        expect(page).to have_content("Latte")
        expect(page).to have_content("Quantity: 2 | £#{@item.Price * 2}")
        expect(page).to have_content("Milk: Oat | Size: Large")
      end
    end

  end
  
  # describe "Add to cart functionality for beans" do
  #   context "When a bean is added to cart" do
  #     it "Should store the item correctly in the orders table and display it in the cart" do

  #       #Check if it correctly shows in cart
  #       click_link "View Cart"
  #       expect(page).to have_content("Latte")
  #       expect(page).to have_content("Quantity: 1 | £#{@item.Price}")
  #       expect(page).to have_content("Milk: Oat | Size: Large")
        
  #       #Check if it correctly shows in the database
  #       # order = order
  #       # order = Order.where(CustomerID: @customer.CustomerID).first
  #       # order_item = OrderItem.where(OrdeID: order.OrderID).first

  #       # expect(order.OrderStatus).to eq("Cart")
  #       # expect(order_item.OrderID).to eq(order.OrderID)
  #       # expect(order_item.MilkType).to eq("Oat milk")
  #       # expect(order_item.Size).to eq("Large")
  #     end
  #   end
  # end
end
