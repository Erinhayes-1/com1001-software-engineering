RSpec.describe "Admin user details controller" do

  before(:each) do
    empty_database
    @customer = add_test_customer_to_db
  end

  def session
    last_request.env['rack.session']
  end

  describe "GET /admin-user-detail-page" do

    it "Correctly renders user details page" do

      # Add all correct sessions while calling page
      get "/admin-user-detail-page", {"account_id" => @customer.CustomerID, "account_type" => "customer"}, 
                                    { "rack.session" => {selected_tab: "refunds", user_id: 1, user_type: "Admin"}}

      expect(last_response).to be_redirect
      expect(last_response.location).to include("/admin-user-detail-page")
    end

  end


  describe "GET /admin-user-detail-page/refund-logs" do

    it "Should set session and work correctly" do
      get "/admin-user-detail-page/refund-logs", {}, { "rack.session" => {selected_account_id: @customer.CustomerID, account_type:"customer",
                                          selected_tab: "refunds", user_id: 1, user_type: "Admin"}}

      expect(session[:selected_tab]).to eq("refunds")
      expect(last_response.status).to eq(200)
    end
    
  end

  describe "GET /admin-user-detail-page/payments" do

    it "Should set session and work correctly" do
      get "/admin-user-detail-page/payments", {}, { "rack.session" => {selected_account_id: @customer.CustomerID, 
                                          account_type:"customer", selected_tab: "payments", user_id: 1, user_type: "Admin"}}    
      
      expect(session[:selected_tab]).to eq("payments")
      expect(last_response.status).to eq(200)
    end
    
  end


  describe "GET /admin-user-detail-page/order-logs" do

    it "Should set session and work correctly" do
      get "/admin-user-detail-page/order-logs", {}, { "rack.session" => {selected_account_id: @customer.CustomerID, 
                                    account_type:"customer", selected_tab: "orders", user_id: 1, user_type: "Admin"}}   

      expect(session[:selected_tab]).to eq("orders")
      expect(last_response.status).to eq(200)
    end
    
  end

  describe "POST /admin-user-details-page/payments/search" do
    context "When no search value is entered" do
      it "Should correctly work and retrun payment" do

        post "/admin-user-detail-page/payments/search", {"payment_search_field" => ""},
                                    { "rack.session" => {selected_account_id: @customer.CustomerID, account_type: "customer", 
                                                        selected_tab: "payments", user_id: 1, user_type: "Admin"}} 

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("")
      end
    end


    context "When a search value is entered" do
      it "Should correctly work and keep search value" do

        post "/admin-user-detail-page/payments/search", {"payment_search_field" => "search"},
                                    { "rack.session" => {selected_account_id: @customer.CustomerID, account_type: "customer", 
                                                        selected_tab: "payments", user_id: 1, user_type: "Admin"}} 

        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("search")
      end
    end

  end


  describe "GET /reset-password" do

    it "Should correctly work and set session 'reset password' to true" do
      get "/reset-password", {}, { "rack.session" => {selected_account_id: @customer.CustomerID, account_type: "customer", 
                                selected_tab: "payments", user_id: 1, user_type: "Admin"}} 
      
      expect(session[:reset_password]).to eq(true)
      expect(last_response).to be_redirect
      expect(last_response.location).to include("/admin-user-detail-page")
    end

  end

  describe "GET /view-manager" do

    it "Takes user to manager" do
      get "/view-manager"
      expect(last_response).to be_redirect
      expect(last_response.location).to include("/manager-dashboard")
    end

  end

  describe "GET /view-barista" do

    it "Takes user to barista" do
      get "/view-barista"
      expect(last_response).to be_redirect
      expect(last_response.location).to include("/barista-dashboard")
    end

  end
end