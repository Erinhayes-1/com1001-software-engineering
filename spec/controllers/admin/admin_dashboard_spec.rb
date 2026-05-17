RSpec.describe "admin dashboard controller" do

  before(:each) do
    empty_database
  end

  def session
    last_request.env['rack.session']
  end

  describe "GET /admin-dashboard" do

    # Testing to see if it redirects to correct page
    context "Redirect logic" do
      
      context "When there is no selected tab" do
        it "redirects" do
          get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }

          expect(last_response).to be_redirect
          expect(last_response.location).to include("/admin-dashboard/admin-open-accounts")
        end
      end

      context "When the selected tab is open" do
        it "redirects to open accounts" do
          get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, 
                                                            user_type: "Admin", 
                                                            selected_tab: "open" } }

          expect(last_response).to be_redirect
          expect(last_response.location).to end_with("/admin-dashboard/admin-open-accounts")
        end
      end

      context "When the selected tab is suspended" do
        it "redirects to suspended accounts" do
          get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, 
                                                            user_type: "Admin", 
                                                            selected_tab: "suspended" } }

          expect(last_response).to be_redirect
          expect(last_response.location).to end_with("/admin-dashboard/admin-suspended-accounts")
        end
      end

      context "When the selected tab is deleted" do
        it "redirects to deleted accounts" do
          get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, 
                                                            user_type: "Admin", 
                                                            selected_tab: "deleted" } }

          expect(last_response).to be_redirect
          expect(last_response.location).to end_with("/admin-dashboard/admin-deleted-accounts")
        end
      end
  
    end


    context "Suspend and delete logic" do

      # Testing to see if it correctly suspends and deletes accounts
      it "Correctly suspends accounts with last login older than six monts" do
        customer = add_test_customer_to_db(status: "open", last_login: Date.today << 7)
        get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }

        customer.reload
        expect(customer.AccountStatus).to eq("suspended")
      end

      it "Does not suspend accounts with last login less than six monts ago" do
        customer = add_test_customer_to_db(status: "open", last_login: Date.today << 5)
        get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }

        customer.reload
        expect(customer.AccountStatus).to eq("open")
      end

      it "Removes accounts that have been deleted for over a month from db" do
        customer = add_test_customer_to_db(status: "deleted", last_login: Date.today << 2)
        get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }

        customer = Customer.first
        expect(customer).to eq(nil)
      end

      it "Does not remove accounts deleted less than a month ago" do
        customer = add_test_customer_to_db(status: "deleted", last_login: Date.today)
        get "/admin-dashboard", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }

        customer.reload
        expect(customer.AccountStatus).to eq("deleted")
      end

    end

  end

  describe "GET admin-dashboard/admin-x-accounts" do

    context "When x = open" do
      it "Should return nothing" do
        get "/admin-dashboard/admin-open-accounts", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }
        expect(session[:selected_tab]).to eq("open")
        expect(last_response.status).to eq(200)
      end
    end

    context "When x = suspended" do
      it "Should return nothing" do
        get "/admin-dashboard/admin-suspended-accounts", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }
        expect(session[:selected_tab]).to eq("suspended")
        expect(last_response.status).to eq(200)
      end
    end

    context "When x = deleted" do
      it "Should return nothing" do
        get "/admin-dashboard/admin-deleted-accounts", {}, { "rack.session" => { user_id: 1, user_type: "Admin" } }
        expect(session[:selected_tab]).to eq("deleted")
        expect(last_response.status).to eq(200)
      end
    end

  end


  describe "POST admin-dashboard/account-search" do

    context "When there is no search query" do
      it "Should return all accounts" do

        customer = add_test_customer_to_db
        get "/admin-dashboard/admin-open-accounts"
        post "/admin-dashboard/account-search", "account_search_field" => ""
        
        expect(last_response.body).to include("Name: #{customer.Name}")
        expect(last_response.status).to eq(200)
      end

    end

    context "When there is a search query" do
      it "Should return all accounts with search query" do

        customer = add_test_customer_to_db(name: "name")
        customer2 = add_test_customer_to_db(name: "other")
        get "/admin-dashboard/admin-open-accounts"
        post "/admin-dashboard/account-search", "account_search_field" => "name"
        
        expect(last_response.body).to include("Name: #{customer.Name}")
        expect(last_response.body).to_not include("Name: #{customer2.Name}")
        expect(last_response.status).to eq(200)
      end
    end

  end

  describe "GET admin-dashboard/order-search" do

    context "When there is a search equal to order query" do
      it "Should return all accounts with search query" do
        empty_database
        customer = add_test_customer_to_db
        order = add_test_order_to_db(order_id: 1, customer_id: customer.CustomerID)
        get "/admin-dashboard/admin-open-accounts"
        get "/admin-dashboard/order-search", "order_id_field" => order.OrderID
        
        expect(last_response.body).to include("#{order.OrderID}")
        expect(last_response.status).to eq(200)
      end
    end

    context "When there is a search equal to order query" do
      it "Should return all accounts with search query" do
        empty_database
        customer = add_test_customer_to_db
        order = add_test_order_to_db(order_id: 1, customer_id: customer.CustomerID)
        get "/admin-dashboard/admin-open-accounts"
        get "/admin-dashboard/order-search", "order_id_field" => order.OrderID
        
        expect(last_response.body).to include("#{order.OrderID}")
        expect(last_response.status).to eq(200)
      end
    end

  end

  describe "GET /create-employee-account" do
    it "Returns a page" do
      get "/create-employee-account"
      expect(last_response.status).to eq(200)
    end
  end


  describe "POST /create-employee-account/submit" do

    context "When no params are given" do
      it "Redirects back to page" do
        post "/create-employee-account/submit"
        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to end_with("/create-employee-account")
      end
    end

    context "When params are given" do
      it "Redirects back to admin dashboard" do
        post "/create-employee-account/submit", "data-type" => "Admin", "data-username" => "name", "data-email" => "email"
        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

  end

  describe "POST /admin/orders/update" do
    it "Redirects back to order search" do

      customer = add_test_customer_to_db
      order = add_test_order_to_db(order_id: 1, customer_id: customer.CustomerID)

      post "/admin/orders/update", "TotalCostData" => "1", "OrderStatusData" => "Pending", "order_id_data" => "#{order.OrderID}"
      expect(last_response).to be_redirect
      expect(last_response.headers["Location"]).to end_with("/admin-dashboard/order-search")
    end
  end

  describe "GET /admin-orders" do
    it "Returns a page" do
      get "/admin-orders"
      expect(last_response.status).to eq(200)
    end
  end


  describe "POST /filter-accounts" do

    before(:each) do
      @customer = add_test_customer_to_db(name:"customer")
      @admin = add_test_employee_to_db
    end
    
    context "When all checks are on" do
      it "Returns all accounts" do

        post "/filter-accounts", { customer_check: "on", manager_check: "on", admin_check: "on", barista_check: "on",},
         { "rack.session" => { selected_tab: "open" } }

        expect(last_response.body).to include("Name: #{@customer.Name}")
        expect(last_response.body).to include("Name: #{@admin.Name}")
        expect(last_response.status).to eq(200)
      end
    end

    context "When one check is on and one isnt" do
      it "Returns all only specific accounts" do
        post "/filter-accounts", { customer_check: "on", manager_check: "on", admin_check: "off", barista_check: "on",},
         { "rack.session" => { selected_tab: "open" } }

        expect(last_response.body).to include("Name: #{@customer.Name}")
        expect(last_response.body).to_not include("Name: #{@admin.Name}")
        expect(last_response.status).to eq(200)
      end
    end

  end

  describe "GET /suspend" do

    context "When params are correctly sent" do
      it "Should suspend account and redirect to admin dashboard" do
        account = add_test_customer_to_db

        get "/suspend", { id: account.CustomerID, account_type: "customer"}
        account.reload
        expect(account.AccountStatus).to eq("suspended")
        expect(last_response.body).to_not include("Name: #{account.Name}")

        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

    context "When params are not correctly sent" do
      it "Should suspend account and redirect to admin dashboard" do        
        get "/suspend"
        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

  end


  describe "GET /reactivate" do

    context "When params are correctly sent" do
      it "Should reactivate account and redirect to admin dashboard" do
        account = add_test_customer_to_db(status: "deleted")

        get "/reactivate", { id: account.CustomerID, account_type: "customer"}
        account.reload
        expect(account.AccountStatus).to eq("open")

        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

    context "When params are not correctly sent" do
      it "Should suspend account and redirect to admin dashboard" do        
        get "/suspend"
        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

  end


  describe "GET /delete" do

    context "When params are correctly sent" do
      it "Should delete account and redirect to admin dashboard" do
        account = add_test_customer_to_db

        get "/delete", { id: account.CustomerID, account_type: "customer"}
        account.reload
        expect(account.AccountStatus).to eq("deleted")

        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

    context "When params are not correctly sent" do
      it "Should suspend account and redirect to admin dashboard" do        
        get "/suspend"
        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

  end

  describe "GET /select-multiple" do
    it "Redirects to admin dashboard and sets session" do
      get "/select-multiple"
      expect(session[:select_multiple]).to eq(true)
      expect(last_response).to be_redirect
      expect(last_response.headers["Location"]).to include("/admin-dashboard")
    end
  end

  describe "GET /select-all" do
    it "Redirects to admin dashboard and sets session" do
      get "/select-all"
      expect(session[:all_checked]).to eq(true)
      expect(last_response).to be_redirect
      expect(last_response.headers["Location"]).to include("/admin-dashboard")
    end
  end

  describe "GET /de-select-all" do
    it "Redirects to admin dashboard and sets session" do
      get "/de-select-all"
      expect(session[:all_checked]).to eq(false)
      expect(last_response).to be_redirect
      expect(last_response.headers["Location"]).to include("/admin-dashboard")
    end
  end

  describe "GET /cancel-select-all" do
    it "Redirects to admin dashboard and sets session" do
      get "/cancel-select-all"
      expect(session[:select_multiple]).to eq(false)
      expect(session[:all_checked]).to eq(false)

      expect(last_response).to be_redirect
      expect(last_response.headers["Location"]).to include("/admin-dashboard")
    end
  end

  describe "POST /admin-dashboard/modify-all-selected" do

    context "When params are correctly given" do
      it "Redirects to admin dashboard, sets session and changes account status" do
        customer1 = add_test_customer_to_db(name: "customer1")
        customer2 = add_test_customer_to_db(name: "customer2")

        post "/admin-dashboard/modify-all-selected", "accounts" => ["#{customer1.CustomerID}/customer", "#{customer2.CustomerID}/customer"],
         "action" => "suspend"
        expect(session[:select_multiple]).to eq(false)
        expect(session[:all_checked]).to eq(false)

        customer1.reload
        expect(customer1.AccountStatus).to eq("suspended")

        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

    context "When params are not correctly given"
      it "Redirects to admin dashboard and sets session" do
        post "/admin-dashboard/modify-all-selected"
        expect(session[:select_multiple]).to eq(false)
        expect(session[:all_checked]).to eq(false)

        expect(last_response).to be_redirect
        expect(last_response.headers["Location"]).to include("/admin-dashboard")
      end
    end

end