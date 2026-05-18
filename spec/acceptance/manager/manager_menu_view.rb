RSpec.describe "Manager Menu Page" do
    before(:each) do
        empty_database
        menu_acceptance_tests

        visit "/manager-dashboard/manager-menu"
    end

    context "Viewing the Menu" do
        it "displays the correct headers in table" do
            expect(page).to have_selector('th', text: "ItemID")
            expect(page).to have_selector('th', text: "ItemDescription")
            expect(page).to have_selector('th', text: "Category")
        end

        it "lists all available items" do
            expect(page).to have_selector('th', text: "Flat White")
            expect(page).to have_selector('th', text: "Ethiopian Beans")
        end
    end

    context "Searching for Items" do
        it "filters the table when searched" do
            fill_in "item_search", with: "Flat"
            click_button

            expect(page).to have_selector("Flat White")
            expect(page).not_to have_selector("Ethiopian Beans")
        end

        it "error message if no items" do
            fill_in "item_search", with: "NonExistentCoffee"
            click_button "Submit"

            expect(page).to have_selector("There are no items called this.")
            expect(page).not_to have_selector(".orders-table")
        end
    end

    context "Adding and Editing" do
        it "navigates to the add item page" do
            click_link "Add a new item to the menu"
            expect(current_path).to eq("/add")
        end

        it "contains edit links for each specific item" do
            within("tr", text: "Flat White")do
                expect(page).to have_link("Edit", href:"/edit?id=20")
                click_link "Edit"
        end
        expect(current_path).to eq("/edit")
        expect(page).to have_current_path("/edit?id=20")
    end


    context "Navigation Bar" do
        it "links back to the Main Dashboard" do
            click_link "Main Dashboard"
            expect(current_path).to eq("/manager-dashboard")
        end
    end

end


