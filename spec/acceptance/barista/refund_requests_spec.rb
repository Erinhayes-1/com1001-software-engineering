#Acceptance tests for the Refund Requests page
#This view and logic is shared across all routes:
# - /barista-dashboard/refund-requests
# - /outgoing-orders/refund-requests
# - /customer-search/refund-requests
#Tests are written against barista dashboard route for efficiency

RSpec.describe "Refund Requests Dashboard" do

    before(:each) do
        empty_database
        #add in test data
        refunds_acceptance_tests
    end

    #Tests filter shows matching refunds
    context "Filtering Accuracy" do

        it "only displays refund requests matching selected filter" do
            visit "/barista-dashboard/refund-requests"
            
            #select filter from the filter dropdown, here use 'Pending'
            select "Pending", from: "status"
            #apply filter
            click_button "Apply Filter"

            #count matching refunds in the db
            pending_count = DB[:Refunds].where(RefundStatus: "Pending").count
            #verify table rows match db count
            expect(page).to have_css("tbody tr", count: pending_count)
        end

        it "displays all refunds when a filter is cleared" do
            visit "/barista-dashboard/refund-requests"
            #clear the filter
            click_button "Clear"

            #count all refunds in the db
            all_count = DB[:refunds].count
            #verify table rows match total count
            expect(page).to have_css("tbody tr", count: all_count)
        end
    end

    context "Refund Status updates correctly" do

        it "updates the RefundStatus in the database when a new status is applied" do
            visit "/barista-dashboard/refund-requests"

            #get refund with ID 1
            refund = DB[:Refunds].where(RefundID: 1).first

            #find the form for refund ID 2 and change its status
            find("input[name='refund_id'][value='1']", visible: false).ancestor("form").find("select").select("Approved")
            #click apply
            find("input[name='refund_id'][value='1']", visible: false).ancestor("form").find("button").click

            #fetch refund 2 from the db
            refund = DB[:Refunds].where(RefundID: 1).first
            #verify status has updated
            expect(refund[:RefundStatus]).to eq("Approved")
        end
    end

    context "14 day expiry rule" do

        it "automatically sets status to Rejected if Refund Request Date is over 14 days from Order Date" do
            visit "/barista-dashboard/refund-requests"

            #check expired refunds are Rejected in the database and that there is at least 
            #one that has been automatically rejected
            expired_refunds = DB[:Refunds].where(RefundStatus: "Rejected").count
            expect(expired_refunds).to be > 0
        end 

        it "displays Expired for refunds older than 14 days" do
            visit "/barista-dashboard/refund-requests"

            #verify expired label appears if any expired refunds exist (there will always be one)
            if DB[:Refunds].count > 0
                expect(page).to have_css("td.expired").or have_content("Expired")
            end
        end
    end

    context "Generate label button" do

        before(:each) do
            #ensure refund 2 exists
            @refund = DB[:Refunds].where(RefundID: 2).first
        end

        it "shows generate label button for refund-related orders with no tracking ID" do
            visit "/barista-dashboard/refund-requests"

            expect(page).to have_button("Generate Label")
        end

        it "generates a tracking ID when the label is clicked" do 
            visit "/barista-dashboard/refund-requests?generate_refund_label=true&refund_id=2"

            updated = DB[:Refunds].where(RefundID: 2).first
            expect(updated[:ExternalTrackID]).to match(/^RA\d{8,9}UK$/)
        end

        it "shows a success message after generating a refund label" do
            visit "/barista-dashboard/refund-requests?generate_refund_label=true&refund_id=2"

            expect(page).to have_content("Return label generated")
            expect(page).to have_content("Customer has been notified.")
        end

        it "does not show generate label button once a refund label exists" do
            visit "/barista-dashboard/refund-requests?generate_refund_label=true&refund_id=2"
            
            visit "/barista-dashboard/refund-requests"

            expect(page).not_to have_button("Generate Label")
        end
    end


    context "shared routes" do

        it "sets status to Rejected if refund is expired from the outgoing-orders route" do
             visit "/outgoing-orders/refund-requests"

            #check expired refunds are Rejected in the database and that there is at least 
            #one that has been automatically rejected
            expired_refunds = DB[:Refunds].where(RefundStatus: "Rejected").count
            expect(expired_refunds).to be > 0
        end 


        it "sets status to Rejected if refund is expired from the customer-search route" do
             visit "/customer-search/refund-requests"

            #check expired refunds are Rejected in the database and that there is at least 
            #one that has been automatically rejected
            expired_refunds = DB[:Refunds].where(RefundStatus: "Rejected").count
            expect(expired_refunds).to be > 0
        end 
    end

end
            








