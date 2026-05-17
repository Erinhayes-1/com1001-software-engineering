RSpec.describe "Checks if cart functionality for both beans and coffee works as intended" do

  before(:each) do
    @customer = login(account_type: "customer")
  end


  describe "Card UI when empty" do

    context "When cart is empty" do
      it "Displays correct error message" do
        click_on "In-Store"
        click_link "View Cart"

        expect(page).to have_content("Your cart is empty")
      end
    end

  end


  describe "Add to cart functionality for coffee" do

    before(:each) do
      @item = add_test_item_to_db(coffee_type: "Latte", price: 2.5)
      click_on "In-Store"

      select("Oat milk", from: "milk_type")
      select("Large", from: "size")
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
        order = order
        order = Order.where(CustomerID: @customer.CustomerID).first
        order_item = OrderItem.where(OrderID: order.OrderID).first

        expect(order.OrderStatus).to eq("Cart")
        expect(order_item.OrderID).to eq(order.OrderID)
        expect(order_item.MilkType).to eq("Oat")
        expect(order_item.Size).to eq("Large")
      end
    end

    context "When a coffee is added to cart multiple times" do
      it "Should increase the quantity shown on the cart and increase the price accordingly" do

        select("Oat milk", from: "milk_type")
        select("Large", from: "size")
        click_button "Add to cart"

        #Check if it correctly shows in cart
        click_link "View Cart"
        expect(page).to have_content("Latte")
        expect(page).to have_content("Quantity: 2 | £#{@item.Price * 2}")
        expect(page).to have_content("Total: £#{@item.Price * 2}")
        expect(page).to have_content("Milk: Oat | Size: Large")
      end
    end

    context "When a coffee is removed from cart" do
      it "Should correctly empty the cart" do

        click_link "View Cart"
        click_button "Remove"
        
        expect(page).to have_content("Your cart is empty")
      end
    end

  end


  describe "Add to cart functionality for beans" do

    before(:each) do
      @item = add_test_item_to_db(category: "Bean", price: 2.5, item_description: "Ethiopian Yirgacheffe 250g")
      click_on "Coffee Beans"
      click_button "Add to cart"
    end

    context "When multiple beans are added to cart" do
      it "Should store the item correctly in the orders table and display it in the cart" do

        #Check if it correctly shows in cart
        click_button "Add to cart"
        click_link "View Cart"
        expect(page).to have_content("Ethiopian Yirgacheffe 250g")
        expect(page).to have_content("Quantity: 2 | £#{@item.Price * 2}")
        
        # Check if it correctly shows in the database
        order = order
        order = Order.where(CustomerID: @customer.CustomerID).first
        order_item = OrderItem.where(OrderID: order.OrderID).first

        expect(order.OrderStatus).to eq("Cart")
        expect(order_item.OrderID).to eq(order.OrderID)
      end
    end
  end
end
