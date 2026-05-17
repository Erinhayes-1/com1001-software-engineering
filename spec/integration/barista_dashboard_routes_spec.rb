# barista dashboard routes integration tests

require "spec_helper"
require "rack/test"

RSpec.describe "Barista Dashboard Routes" do
    include Rack::Test::Methods

    def app
        Sinatra::Application
    end

    before(:each) do
        empty_database
        dashboard_acceptance_tests
    end

    it "loads the barista dashboard" do
        get "/barista-dashboard" , {}, { 'rack.session' => {user_type: "barista",
            user_id: 1 }}
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Refund Requests")
    end

    it "displays today's in-store orders" do
        get "/barista-dashboard", {}, { 'rack.session' => {user_type: "barista",
            user_id: 1 }}
        expect(last_response.body).to include("100")
        expect(last_response.body).to include("101")
    end

    it "displays correct dashboard card values" do
        get "/barista-dashboard", {}, { 'rack.session' => {user_type: "barista",
            user_id: 1 }}
        expect(last_response.body).to include("£9.5")
        expect(last_response.body).to include(">1<")
        expect(last_response.body).to include(">1<")
    end

    it "displays stock levels" do
        get "/barista-dashboard" , {}, { 'rack.session' => {user_type: "barista",
            user_id: 1 }}
        expect(last_response.body).to include("Test Coffee")
        expect(last_response.body).to include("100")
        expect(last_response.body).to include("10")
    end

    it "marks item as out of stock" do
        post "/barista-dashboard/mark-out-of-stock" , {
            "item_id" => "3" },
        { 'rack.session' => {user_type: "barista", user_id: 1 }}

        stock = DB[:Stocks].where(ItemID: 3).first
        expect(stock[:StockNum]).to eq(0)
    end
end



