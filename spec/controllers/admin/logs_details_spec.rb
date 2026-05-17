RSpec.describe "Admin log details controller" do

  before(:each) do
    empty_database
    @customer = add_test_customer_to_db
    @order = add_test_order_to_db(order_id: 1, customer_id: @customer.CustomerID)
    @payment = add_test_payment_to_db(order_id: @order.OrderID)
    @refund = add_test_refund_to_db(order_id: @order.OrderID, customer_id: @customer.CustomerID)
  end

  def session
    last_request.env['rack.session']
  end

  describe "GET /admin-log-details" do

    it "Correctly renders log details page for orders" do

      # Add all correct sessions while calling page
      get "/admin-log-details", {"log_id" => @order.OrderID, "log_type" => "order"}, 
                                    { "rack.session" => {user_id: 1, user_type: "Admin"}}

      expect(session[:log_type]).to eq("order")
      expect(last_response.status).to eq(200)
    end


    it "Correctly renders log details page for payments" do

      # Add all correct sessions while calling page
      get "/admin-log-details", {"log_id" => @payment.PaymentID, "log_type" => "payment"}, 
                                    { "rack.session" => {user_id: 1, user_type: "Admin"}}

     expect(session[:log_type]).to eq("payment")
      expect(last_response.status).to eq(200)
    end


    it "Correctly renders log details page for refunds" do

      # Add all correct sessions while calling page
      get "/admin-log-details", {"log_id" => @refund.RefundID, "log_type" => "refund"}, 
                                    { "rack.session" => {user_id: 1, user_type: "Admin"}}

     expect(session[:log_type]).to eq("refund")
      expect(last_response.status).to eq(200)
    end

  end

  describe "GET /admin-log-details/update-payment" do

    context "When correct params are passed in" do
      it "Should correctly load" do
        get "admin-log-details/update-payment", {"log_id" => @payment.PaymentID}
      expect(last_response.status).to eq(200)
      end
    end

  end

  describe "POST /update-payment" do

    context "When correct params are passed in" do
      it "Should correctly load" do
        post "/update-payment", {"payment_id" => @payment.PaymentID, "status" => "Test", "method" => "Test"}

        expect(last_response).to be_redirect
        expect(last_response.location).to include("/admin-log-details")
      end
    end

  end

  describe "POST /update-refund" do

    context "When correct params are passed in" do
      it "Should correctly load" do
        post "/update-refund", {"refund_id" => @refund.RefundID, "status" => "Refunded", "reason" => "Test"}

        expect(last_response).to be_redirect
        expect(last_response.location).to include("/admin-log-details")
      end
    end

    context "When reason is nil" do
      it "Should correctly load" do
        post "/update-refund", {"refund_id" => @refund.RefundID, "status" => "Test", "reason" => "Test"}
        
        expect(last_response).to be_redirect
        expect(last_response.location).to include("/admin-log-details")
      end
    end

  end

  describe "GET /admin-log-details/update-refund" do

    context "When correct params are passed in" do
      it "Should correctly load" do
        get "admin-log-details/update-refund", {"log_id" => @refund.RefundID}
      expect(last_response.status).to eq(200)
      end
    end

  end



end
