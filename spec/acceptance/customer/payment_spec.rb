RSpec.describe "Checks if payment functionality works as intended" do

  before(:each) do
    go_to_payment
  end

  #Helper methods
  def go_to_payment
    @item = Item.first
    @item = add_test_item_to_db(coffee_type: "Latte", price: 2.5) if @item.nil?
    visit "/customer-dashboard/in-store-item-menu"
    
    click_button "Add to cart"
    click_link "View Cart"
  end

  def fill_payment_details
    fill_in("account_number", with: "77777777")
    fill_in("sort_code", with: "666666")
    fill_in("name", with: "name")
  end


  context "When account is not logged in" do

    it "Should take account to login page after continuing to payment" do
      click_button "Proceed to Payment"
      click_button "Continue to Payment"
      expect(page).to have_current_path("/log-in")
    end
  end


  context "When account is logged in and user pays" do

    before(:each) do
      @customer = login(account_type: "customer")
      go_to_payment
      click_button "Proceed to Payment"
      click_button "Continue to Payment"
    end

    it "Should update the database" do
      fill_payment_details
      click_link "Confirm Payment"

      #Check if it is stored in history
      order = Order.where(CustomerID: @customer.CustomerID).first
      expect(order).to_not eq(nil)
      expect(order.TotalCost).to eq(2.5)
    end

  end


  context "When there item is shipped" do

    before(:each) do
      @customer = login(account_type: "customer")
      go_to_payment
      click_button "Proceed to Payment"
      choose "Shipping"
      click_button "Continue to Payment"
    end

    it "Should update the payment correctly to add £3.99" do
      fill_payment_details
      click_link "Confirm Payment"

      #Check if it is stored in history
      order = Order.where(CustomerID: @customer.CustomerID).first
      expect(order).to_not eq(nil)
      expect(order.TotalCost).to eq(2.5 + 3.99)
    end


    it "Should take user to a payment page and correctly confirm the payment" do

      expect(page).to have_content("External Payment Vendor")
      fill_payment_details

      click_link "Confirm Payment"
      expect(page).to have_content("Payment Succesfull")
      expect(page).to have_content("Order Type: Shipping")
      expect(page).to have_content("Shipping ID:")
      expect(page).to have_content("Shipping fee added: £3.99")
    end

  end

  context "When customer has loyalty stamps over 10" do

    it "Customer should get a free drink" do

      customer = login(account_type: "customer")
      loyalty = Loyalty.new
      loyalty.StampCount = 10
      loyalty.CustomerID = customer.CustomerID
      loyalty.save_changes

      go_to_payment
      click_button "Proceed to Payment"
      click_button "Continue to Payment"

      fill_payment_details
      click_link "Confirm Payment"
      click_link "View Purchase history"

      # Expect the coffee to be free
      expect(page).to have_content(0.0)
    end

  end

end
