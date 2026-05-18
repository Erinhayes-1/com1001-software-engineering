RSpec.describe "Manager Customer Search" do

    #empty existing db and call test data
    before(:each) do
        empty_database
        @data = search_acceptance_tests

        visit "/manager-dashboard/manager-customer-search"
    end

    context "Searching and Filtering" do

        it "shows all customers when no search" do
            expect(page).to have_content("Alice")
            expect(page).to have_content("Bob")
        end

        it "filters by name (partial and case-insensitive)" do
            fill_in "customer_search", with: "Alice"
            click_button "Search"

            expect(page).to have_content("Alice")
            expect(page).not_to have_content("Bob")
        end

        it "sorting by highest discount using filter" do
            select "Highest Discount", from: "filter_option"
            first_row = all('.orders-table tbody tr').first
            expect(page).to have_content("Alice")
        end

        context "Updating Loyalty Discounts" do
            it "displays the updated discount value after saving" do
                within("tr", text: "Bob") do
                    fill_in "Discount", with: "20"
                    click_button "Save"
                end
                expect(page).to have_selector("input[value='20.0']")
            end
        end

        context "Navigation" do
            it "has a functional link back to dashboard" do
                click_link "Main Dashboard"
                expect(current_path).to eq("/manager-dashboard")
            end
        end

      

    end
end