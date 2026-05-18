# integration testing for outgoing orders controller routes
require "spec_helper"
require "rack/test"

RSpec.describe "Outgoing Orders Routes" do
    include Rack::Test::Methods

    def app 
        Sinatra::Application
    end

    before(:each) do
        empty_database
        orders_acceptance_tests
    end

    it "loads the outgoing orders page from barista dashboard" do
        get "/barista-dashboard/outgoing-orders"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Outgoing Orders")
    end

    it "loads the outgoing orders page from customer search" do
        get "/barista-dashboard/customer-search"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Outgoing Orders")
    end

    it "loads the outgoing orders page from refund requests" do
        get "/barista-dashboard/refund-requests"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Outgoing Orders")
    end

    it "updates order status via POST" do
        post "/barista-dashboard/outgoing-orders/update-status", {
            order_id: 1,
            order_status: "Ready to Ship"
        }

        updated = DB[:Orders].where(OrderID: 1).first
        expect(updated[:OrderStatus]).to eq("Ready to Ship")
    end

    it "generates a shipping label when needed" do
        get "/barista-dashboard/outgoing-orders", {
            generate_label_trigger: "true",
            order_id: 1
        }

        updated = DB[:Orders].where(OrderID: 1).first
        expect(updated[:TrackingID]).to match(/^ON\d{8,9}UK$/)
        expect(last_response.body).to include("Label generated")
    end

    it "filters online orders by status" do
        get "/barista-dashboard/outgoing-orders", {
            order_status_list: "To Fulfil"
        }

        filtered_count = DB[:Orders].where(OrderStatus: "To Fulfil", OrderType: "Online").count
        expect(last_response.body.scan(/<tr>.*?<td>/m).count).to eq(filtered_count)
    end
end