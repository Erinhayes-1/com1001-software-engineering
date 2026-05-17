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

end