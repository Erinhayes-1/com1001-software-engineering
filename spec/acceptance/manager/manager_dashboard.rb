#Acceptance tests for the barista dashboard

RSpec.describe "Manager Dashboard" do

    #empty existing db and call test data
    before(:each) do
        empty_database
        dashboard_acceptance_tests

        visit "/manager-dashboard"
    end

    context "Dashboard Metric cards" do
        
        it "displays the correct total revenue for today" do
            expect(page).to have_selector('.card-label', text: "Total Revenue Today")
            expect(page).to have_selector('.card-value', text: /£9\.5/)
        end
        
        it "shows the correct number of pending refunds" do
            expect(page).to have_selector('.card-label', text: "Pending Refunds")
            expect(page).to have_selector('.card-value', text: "1")
        end

        it "shows the correct number of accounts" do
            expect(page).to have_selector('.card-label', text: "Account Holders")
            expect(page).to have_selector('.card-value', text: "2")
        end

        it "shows the correct number of coffees redeemed" do
            expect(page).to have_selector('.card-label', text: "Free Coffees Redeemed")
            expect(page).to have_selector('.card-value', text: "1")
        end

    end

    context "Top Selling Items" do

        it "shows a list of the top selling items" do
          within('.dashboard-card', text: "Top Selling Items") do
              expect(page).to have_content("Test Coffee")
              expect(page).to have_content("2 sold")
          end
        end
        it "trigger for low stock" do
          within('.dashboard-card', text: "Low Stock Alerts") do

              expect(page).to have_css('li[style*="color: red"]')
              expect(page).to have_content("10 left")
          end
        end
        it "navigates to the stock page" do
          within('.dashboard-card', text: "Low Stock Alerts") do
              click_link "Restock Now"
          end
          expect(current_path).to eq("/manager-dashboard/manager-stock-page")
        end

    end

    
end


