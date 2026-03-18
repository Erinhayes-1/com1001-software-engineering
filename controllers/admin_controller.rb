get "/admin-dashboard" do
  @customers = Customer.all
  erb :"admin/admin_dashboard"
end

get "/account-search-all" do
  search_term = params[:account_search_field]
  all_customers = Customer.all

  if search_term.nil? || search_term.empty?
    @customers = all_customers
  else
    @customers = all_customers.select do |customer|
      customer[:Name].to_s.downcase.include?(search_term.downcase)
    end
  end

  @search_term = search_term
  erb :"admin/admin_dashboard"
end

get "/account-search-open" do
  search_term = params[:account_search_field]
  all_customers = Customer.where(AccountStatus: "active").all

  if search_term.nil? || search_term.empty?
    @customers = all_customers
  else
    @customers = all_customers.select do |customer|
      customer.Name.downcase.include?(search_term.downcase)
    end
  end

  @search_term = search_term
  erb :"admin/admin_open_accounts"
end

get "/account-search-suspended" do
  search_term = params[:account_search_field]
  all_customers = Customer.where(AccountStatus: "suspended").all

  if search_term.nil? || search_term.empty?
    @customers = all_customers
  else
    @customers = all_customers.select do |customer|
      customer.Name.downcase.include?(search_term.downcase)
    end
  end

  @search_term = search_term
  erb :"admin/admin_suspended_accounts"
end

get "/account-search-deleted" do
  search_term = params[:account_search_field]
  all_customers = Customer.where(AccountStatus: "deleted").all

  if search_term.nil? || search_term.empty?
    @customers = all_customers
  else
    @customers = all_customers.select do |customer|
      customer.Name.downcase.include?(search_term.downcase)
    end
  end

  @search_term = search_term
  erb :"admin/admin_deleted_accounts"
end

get "/admin-open-accounts" do
  @customers = Customer.where(AccountStatus: "active")
  session[:selected_tab] = "open_accounts"
  erb :"admin/admin_open_accounts"
end

get "/admin-suspended-accounts" do
  @customers = Customer.where(AccountStatus: "suspended")
  session[:selected_tab] = "suspended_accounts"
  erb :"admin/admin_suspended_accounts"
end

get "/admin-deleted-accounts" do
  @customers = Customer.where(AccountStatus: "deleted")
  session[:selected_tab] = "deleted_accounts"
  erb :"admin/admin_deleted_accounts"
end

get "/admin-user-detail-page" do
  erb :"admin/admin_user_details"
end

get "/admin-log-details" do
  erb :"admin/admin_log_details"
end

get "/create-employee-account" do
  erb :"admin/admin_create_employee_account"
end

get "/admin-orders" do
  erb :"admin/admin_view_orders"
end


# get "/filter-accounts" do
#     @test = params.fetch("test","")
#     puts @test
#     redirect "/admin-dashboard"
# end

# get "sort-accounts" do
# end