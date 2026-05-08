# Acceptance tests for the Outgoing Orders page, note that this view and logic is
# shared across all common routes:
#   - /barista-dashboard/outgoing-orders
#   - /refund-requests/outgoing-orders
#   - /customer-search/outgoing-orders
# these tests are written from the barista dashboard route

RSpec.describe "Outgoing Orders Dashboard" do

    #empty existing db and call test data
    before(:each) do
        empty_database
        orders_acceptance_tests
    end

    #verfiy that when a Barista changes an OrderStatus, it actually changes in the db
    context "Order Status updating correctly" do

        it "updates the OrderStatus in the database when a new status is selected and applied" do 
            #visit the outgoing orders page
            visit "/barista-dashboard/outgoing-orders"
            
            #find the table row for orderID 1
            row = find("tr", text: "#1")
            #the first form is the status update form
            form = row.all("form").first
            #change the status
            form.find("select[name='order_status']").select("Shipped")
            #click button to submit
            form.find("button").click

            #fetch the updated order from the database
            order = DB[:Orders].where(OrderID: 1).first
            # verify the OrderStatus has been changed
            expect(order[:OrderStatus]).to eq("Shipped")
        end
   end

    #tests that the filter for whole table only shows matching orders to filter selected
    context "Filtering Accuracy" do

        it "only displays matching orders from db to selected filter dropdown status" do
            visit "/barista-dashboard/outgoing-orders"

            #select a status from filter dropdown, here use "Shipped"
            select "Shipped", from: "order_status_list"
            #apply filter
            click_button "Apply Filter"

            #count matching orders to Shipped in database
            shipped_count = DB[:Orders].where(OrderStatus: "Shipped", OrderType: "Online").count
            #verify table rows match database count
            expect(page).to have_css("tbody tr", count: shipped_count)
        end

        it "displays all online orders when filter is cleared" do
            visit "/barista-dashboard/outgoing-orders"

            #clear active filter
            click_button "Clear"

            #count all online orders in db
            all_count = DB[:Orders].where(OrderType: "Online").count
            #verify table rows match
            expect(page).to have_css("tbody tr", count: all_count)
        end
    end

    context "Generate Label" do

        after(:each) do
            #reset order after each test so next one starts clean
            DB[:Orders].where(OrderID: test_order_id)
                       .update(TrackingID: nil, OrderStatus: 'To Fulfil') if test_order_id
        end

        #helper to find an order that has payment status paid and no tracking id
        let(:test_order_id) do
            #find the first order matching these requirements
            order = DB[:Orders].join(:Payments, OrderID: :OrderID)
                       .where(Sequel[:Orders][:OrderType] => 'Online')
                       .where(Sequel[:Orders][:TrackingID] => nil)
                       .where(Sequel[:Payments][:PaymentStatus] => 'Paid')
                       .select(Sequel[:Orders][:OrderID])
                       .first
            order[:OrderID] if order  
        end
                        

        it "shows the Generate Label button when payment status is paid and tracking id is NULL" do
            #identify order to use
            pending "No eligible orders found" unless test_order_id

            visit "/barista-dashboard/outgoing-orders"

            #verify button is present for correct orders 
            expect(page).to have_button "Generate Label"
        end

        #when label is clicked it should generate a tracking number
        it "generates a unique 5 digit tracking ID" do
            pending "No eligible orders found" unless test_order_id

            #trigger label generation
            visit "/barista-dashboard/outgoing-orders?generate_label_trigger=true&order_id=#{test_order_id}"

            updated = DB[:Orders].where(OrderID: test_order_id).first 
            #verify the tracking ID is between specified range
            expect(updated[:TrackingID]).to be_between(60009,61000)
        end

        #when tracking ID is created, it automatically changes status to ready to ship
        it "updates order status to Ready To Ship" do
            pending "No eligible orders found" unless test_order_id

            visit "/barista-dashboard/outgoing-orders?generate_label_trigger=true&order_id=#{test_order_id}"

            updated =  DB[:Orders].where(OrderID: test_order_id).first 
            #verify the status has changed
            expect(updated[:OrderStatus]).to eq("Ready to Ship")
        end

        it "shows success message after label is generated" do
            pending "No eligible orders found" unless test_order_id

            visit "/barista-dashboard/outgoing-orders?generate_label_trigger=true&order_id=#{test_order_id}"

            #verify success message with key words
            expect(page).to have_content "Label generated"
            expect(page).to have_content "notified"
        end
    end

    context "shared routes" do
        it "generates a tracking ID from the refund-requests route" do
            pending "No eligible orders found" unless test_order_id

            #trigger label generation
            visit "/refund-requests/outgoing-orders?generate_label_trigger=true&order_id=#{test_order_id}"

            updated = DB[:Orders].where(OrderID: test_order_id).first 
            #verify the tracking ID is between specified range
            expect(updated[:TrackingID]).to be_between(60009,61000)
        end

         it "generates a tracking ID from the customer-search route" do
            pending "No eligible orders found" unless test_order_id

            #trigger label generation
            visit "/customer-search/outgoing-orders?generate_label_trigger=true&order_id=#{test_order_id}"

            updated = DB[:Orders].where(OrderID: test_order_id).first 
            #verify the tracking ID is between specified range
            expect(updated[:TrackingID]).to be_between(60009,61000)
        end
    end
end

