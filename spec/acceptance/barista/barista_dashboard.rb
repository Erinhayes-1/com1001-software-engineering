#Acceptance tests for the barista dashboard

RSpec.describe "Barista Dashboard" do

    #empty existing db and call test data
    before(:each) do
        empty_database
        dashboard_acceptance_tests

        visit "/barista-dashboard"
    end

    context "Dashboard Metric cards" do
        
        it "displays the correct total revenue for today" do
            #order 100 + order 101 = 9.50
            expect(page).to have_selector('.card-label', text: "Total Revenue Today")
            expect(page).to have_selector('.card-value', text: /£9\.5/)
        end
        
        it "shows the correct number of pending refunds" do
            expect(page).to have_selector('.card-label', text: "Pending Refunds")
            expect(page).to have_selector('.card-value', text: "1")
        end

        it "shows the correct number of orders to fulfil" do
            expect(page).to have_selector('.card-label', text: "Orders To Fulfil")
            expect(page).to have_selector('.card-value', text: "1")
        end

        it "shows the correct number of coffees redeemed" do
            expect(page).to have_selector('.card-label', text: "Free Coffees Redeemed")
            expect(page).to have_selector('.card-value', text: "1")
        end

    end

    context "stock table" do

         it "shows a restock warning for items below threshold" do
            within('#stock-table') do

                expect(page).to have_content("Yes")
                expect(page).to have_css('span[style*="color:red"]')
            end
        end

        it "shows adequate stock for items above threshold" do
            within('#stock-table') do

                expect(page).to have_content("No")
                expect(page).to have_css('span[style*="color:green"]')
            end
        end
    end

    context "in-store orders table" do

        it "lists all in-store orders today with correct details" do
            within('#todays-orders') do

                expect(page).to have_content("#100")
                expect(page).to have_content("Latte")
                expect(page).to have_content(/£7\.0/)
                expect(page).to have_content("Card")
                expect(page).to have_content("false")
            end
        end

        it "correctly identifies the redeemed coffee" do

            expect(page).to have_content("true")
        end
    end
end


