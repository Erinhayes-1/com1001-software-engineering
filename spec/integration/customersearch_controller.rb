# integration testing for customer search barista controller

require "spec_helper"
require "rack/test"

RSpec.describe "Customer Search routes" do
    include Rack::Test::Methods

    def app
        Sinatra::Application
    end

    before(:each) do
        empty_database
        search_acceptance_tests
    end

    it "loads the customer search page from barista dashboard" do
        get "/barista-dashboard/customer-search"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Customer Search")
    end

     it "loads the customer search page from refund requests page" do
        get "/refund-requests/customer-search"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Customer Search")
    end

     it "loads the customer search page from outgoing orders page" do
        get "/outgoing-orders/customer-search"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Customer Search")
    end

    it "returns matching customers when searching by name" do
        get "/barista-dashboard/customer-search" , {
            customer_text_field: "Alice"
        }

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Alice")
    end

    it "adds a stamp to a customer with a loyalty account" do
        get "/barista-dashboard/customer-search" , {
            add_stamp_trigger: "true",
            customer_id: 1
        }

        loyalty = DB[:Loyalty].where(CustomerID: 1).first
        expect(loyalty[:StampCount]).to eq(4)
    end

    it "goes back to 0 after 10 stamps and adds 5.00 to account balance" do
        get "/barista-dashboard/customer-search", {
            add_stamp_trigger: "true",
            customer_id: 2
        }
        loyalty = DB[:Loyalty].where(CustomerID: 2).first
        expect(loyalty[:StampCount]).to eq(0)
        expect(loyalty[:Discount]).to eq(5.0)
    end
end