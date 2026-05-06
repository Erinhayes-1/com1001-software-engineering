# Acceptance tests for the Outgoing Orders page, note that this view and logic is
# shared across all common routes:
#   - /barista-dashboard/barista_customer_search
#   - /refund-requests/barista_customer_search
#   - /customer-search/barista_customer_search
# these tests are written from the barista dashboard route

RSpec.describe "Barista Customer Search" do

    #empty existing db and call test data
    before(:each) do
        empty_database
        @data = search_acceptance_tests
    end

    it "shows all customers when no search" do
        visit "/barista-dashboard/customer-search"
        expect(page).to have_content("Alice")
        expect(page).to have_content("Bob")
        expect(page).not_to have_content("Carly")
    end

    it "filters by name (partial and case-insensitive)" do
        visit "/barista-dashboard/customer-search?customer_text_field=ali"
        expect(page).to have_content("Alice")
        expect(page).not_to have_content("Bob")
        expect(page).not_to have_content("Carly")
    end

    it "filters by loyalty number" do
        visit "/barista-dashboard/customer-search?customer_text_field=123"
        expect(page).to have_content("Alice")
        expect(page).not_to have_content("Bob")
        expect(page).not_to have_content("Carly")
    end

    it "increases stamp count by one for stamps < 10" do
        visit "/barista-dashboard/customer-search?add_stamp_trigger=true&customer_id=#{@data[:alice].CustomerID}"
        updated = Loyalty.where(CustomerID: @data[:alice].CustomerID).first
        expect(updated[:StampCount]).to eq(4)
        expect(updated[:Discount]).to eq(0.0)
    end

    it "returns stamps back to 0 and adds 5.00 to account when at 9 stamps" do
         visit "/barista-dashboard/customer-search?add_stamp_trigger=true&customer_id=#{@data[:bob].CustomerID}"
        updated = Loyalty.where(CustomerID: @data[:bob].CustomerID).first
        expect(updated[:StampCount]).to eq(0)
        expect(updated[:Discount]).to eq(5.0)
    end

    it "does nothing for customers without a loyalty account" do
         visit "/barista-dashboard/customer-search?add_stamp_trigger=true&customer_id=#{@data[:carly].CustomerID}"
        expect(Loyalty.where(CustomerID: @data[:carly].CustomerID).count).to eq(0)
    end

    it "preserves search term after add stamp is completed" do
        visit "/barista-dashboard/customer-search?customer_text_field=alice"
        within("tr", text: "Alice") {click_button "Add Stamp"}
        expect(find("input[name='customer_text_field']").value).to eq("Alice")
    end

    it "increases stamp count and stays on the same filtered search result" do
        #start with a search term
        visit "/barista-dashboard/customer-search?customer_text_field=alice"

        #ensure only Alice is shown before clicking
        expect(page).to have_content("Alice")
        expect(page).not_to have_content("Bob")
        expect(page).not_to have_content("Carly")

        within("tr", text: "Alice") do
            click_button "Add Stamp"
        end

        #page should still be filtered
        expect(find("input[name='customer_text_field']").value).to eq("Alice")
        expect(page).to have_content("Alice")
        expect(page).not_to have_content("Bob")
        expect(page).not_to have_content("Carly")

        #check stamp has incremented
        updated = Loyalty.where(CustomerID: @data[:alice].CustomerID).first
        expect(updated[:StampCount]).to eq(4)
    end
 
    context "check shared routes" do 
        it "applies add_Stamp on refund-requests route" do
            visit "/refund-requests/customer-search?add_stamp_trigger=true&customer_id=#{@data[:alice].CustomerID}"
            updated = Loyalty.where(CustomerID: @data[:alice].CustomerID).first
            expect(updated[:StampCount]).to eq(4)
        end

        it "applies add_Stamp on outgoing-orders route" do
            visit "/outgoing-orders/customer-search?add_stamp_trigger=true&customer_id=#{@data[:alice].CustomerID}"
            updated = Loyalty.where(CustomerID: @data[:alice].CustomerID).first
            expect(updated[:StampCount]).to eq(4)
        end
    end
end