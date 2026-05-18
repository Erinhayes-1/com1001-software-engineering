RSpec.describe "Manager Stock Page" do
    before(:each) do
        empty_database
        stock_acceptance_tests

        visit "/manager-dashboard/manager-stock-page"

    end

    context "Displaying Stock Levels" do
        it "shows items with their current stock status" do
            expect(page).to have_content("Latte Beans")
            expect(page).to have_content("OK (50)")

            expect(page).to have_content("Espresso Roast")
            expect(page).to have_content("LOW STOCK (5 left)")

            expect(page).to have_content("Decaf Beans")
            expect(page).to have_content("OUT OF STOCK")

        end
    end

    context "Filtering and Sorting" do
        it "filters the list when a selection is made" do
            select "Least → Most Stock", from: "filter_option" 
            first_row = all('.orders-table tbody tr').first
            expect(first_row).to have_content("Decaf Beans")
        end
    end

    context "Updating Thresholds" do
        it "allows the manager to update low thresholds values" do
            within("tr", text: "Latte Beans") do
                fill_in "LowThreshold", with: "25"
                click_button "Save"
            end

            expect(page).to have_selector("input[value='25']")
        end
    end

    context "Navigation" do
        it "navigates back to the main dashboard" do
            click_link "Main Dashboard"
            expect(current_path).to eq("/manager-dashboard")
        end

        it "navigates to the menu page" do
            click_link "Menu"
            expect(current_path).to eq("/manager-dashboard/manager-menu")
        end
    end
end

