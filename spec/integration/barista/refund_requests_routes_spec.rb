# refund requests controller integration tests

require "spec_helper"
require "rack/test"

RSpec.describe "Refund Request routes" do
    include Rack::Test::Methods

    def app
        Sinatra::Application
    end

    before(:each) do
        empty_database
        refunds_acceptance_tests
    end

    it "loads the refund requests page from barista dashboard" do
        get "/barista-dashboard/refund-requests"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Refund Requests")
    end

    it "loads the refund requests page from customer search" do
        get "/barista-dashboard/customer-search"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Refund Requests")
    end

    it "loads the refund requests page from outgoing orders" do
        get "/barista-dashboard/outgoing-orders"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Refund Requests")
    end

    it "updates refund status via GET" do
        get "/barista-dashboard/refund-requests", {
            refund_id: 1,
            refund_status: "Approved",
            manual_update: "true"
        }

        updated = DB[:Refunds].where(RefundID: 1).first
        expect(updated[:RefundStatus]).to eq("Approved")
        expect(last_response.status).to eq(200)
    end

    it "generates a refund label when requested" do
        get "/barista-dashboard/refund-requests?generate_refund_label=true&refund_id=2"

        updated = DB[:Refunds].where(RefundID: 2).first
        expect(updated[:ExternalTrackID]).to match(/^RA\d{8,9}UK$/)
        expect(last_response.body).to include("Return label generated")
    end

    it "auto-rejects expired refunds" do
        get "/barista-dashboard/refund-requests"

        expired = DB[:Refunds].where(RefundStatus: "Rejected").count
        expect(expired).to be > 0
    end

end