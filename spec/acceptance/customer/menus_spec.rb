RSpec.describe "Checks if coffee and beans menus are displayed and work correctly" do

  describe "Items menu" do

    context "When there are no items in the items database" do
      it "displays correct message" do
        visit "/customer-dashboard/in-store-item-menu"
        expect(page).to have_content("No items currently available.")
      end
    end

    context "When there are items in the items database" do
      it "Correctly displays the items" do
        add_test_item_to_db(coffee_type: "Latte")
        add_test_item_to_db(coffee_type: "Cappucino")

        visit "/customer-dashboard/in-store-item-menu"
        expect(page).to have_content("Latte")
        expect(page).to have_content("Cappucino")
      end
    end

    context "When an item is favourited and account isn't logged in" do
      it "Redirects to login" do
        item = add_test_item_to_db(coffee_type: "Latte")
        visit "/customer-dashboard/in-store-item-menu"

        #Click favorite button
        click_button "♥"
        expect(page).to have_content("Log In")
      end
    end

    context "When an item is favourited and account logs in" do
      it "Add item and customer to favorites database" do

        item = add_test_item_to_db(coffee_type: "Latte")
        customer = add_test_customer_to_db(email: "email", password: "pass")
        visit "/customer-dashboard/in-store-item-menu"

        #Click favorite button
        click_button "♥"
        fill_in("email", with: "email")
        fill_in("password", with: "pass")
        click_button "Log in"

        expect(DB[:Favourites].where(CustomerID: customer.CustomerID, ItemID: item.ItemID)).to_not eq(nil)
      end
    end

    context "When an item is favourited and account is already logged in" do
      it "Add item and customer to favorites database" do

        item = add_test_item_to_db(coffee_type: "Latte")
        customer = login(account_type: "customer")

        visit "/customer-dashboard/in-store-item-menu"

        #Click favorite button
        click_button "♥"
        expect(DB[:Favourites].where(CustomerID: customer.CustomerID, ItemID: item.ItemID).first).to_not eq(nil)
      end
    end

    context "When an item is favourited and then unfavourited" do
      it "Item should be removed from favourited database" do

        item = add_test_item_to_db(coffee_type: "Latte")
        customer = login(account_type: "customer")

        visit "/customer-dashboard/in-store-item-menu"

        #Click favorite button
        click_button "♥"
        click_button "♥"
        expect(DB[:Favourites].where(CustomerID: customer.CustomerID, ItemID: item.ItemID).first).to eq(nil)
      end
    end

  end

  describe "Beans menu" do

    context "When there are no items in the items database" do
      it "displays correct message" do
        visit "/customer-dashboard/beans-menu"
        expect(page).to have_content("No items currently available.")
      end
    end

    context "When there are items in the items database" do
      it "Correctly displays the items" do
        add_test_item_to_db(item_description: "Ethiopian Yirgacheffe 270g", category: "Bean")
        add_test_item_to_db(item_description: "Arabic Madina Reserva 270g", category: "Bean")

        visit "/customer-dashboard/beans-menu"
        expect(page).to have_content("Ethiopian Yirgacheffe 270g")
        expect(page).to have_content("Arabic Madina Reserva 270g")
      end
    end

    context "When an item is favourited and account isn't logged in" do
      it "Redirects to login" do
        item = add_test_item_to_db(item_description: "Ethiopian Yirgacheffe 270g", category: "Bean")

        visit "/customer-dashboard/beans-menu"

        #Click favorite button
        click_button "♥"
        expect(page).to have_content("Log In")
      end
    end

    context "When an item is favourited and account logs in" do
      it "Add item and customer to favorites database" do

        item = add_test_item_to_db(item_description: "Ethiopian Yirgacheffe 270g", category: "Bean")
        customer = add_test_customer_to_db(email: "email", password: "pass")
        visit "/customer-dashboard/beans-menu"

        #Click favorite button
        click_button "♥"
        fill_in("email", with: "email")
        fill_in("password", with: "pass")
        click_button "Log in"

        expect(DB[:Favourites].where(CustomerID: customer.CustomerID, ItemID: item.ItemID)).to_not eq(nil)
      end
    end

    context "When an item is favourited and account is already logged in" do
      it "Add item and customer to favorites database" do

        item = add_test_item_to_db(item_description: "Ethiopian Yirgacheffe 270g", category: "Bean")
        customer = login(account_type: "customer")

        visit "/customer-dashboard/beans-menu"

        #Click favorite button
        click_button "♥"
        expect(DB[:Favourites].where(CustomerID: customer.CustomerID, ItemID: item.ItemID)).to_not eq(nil)
      end
    end

  end

end
