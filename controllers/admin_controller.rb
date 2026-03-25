get "/admin-dashboard" do
  redirect "/admin-dashboard/admin-open-accounts"
end

get "/admin-dashboard/admin-open-accounts" do
  set_checks
  session[:selected_tab] = "open"
  get_accounts
  erb :"admin/admin_dashboard"
end

get "/admin-dashboard/admin-suspended-accounts" do
  set_checks
  session[:selected_tab] = "suspended"
  get_accounts
  erb :"admin/admin_dashboard"
end

get "/admin-dashboard/admin-deleted-accounts" do
  set_checks
  session[:selected_tab] = "deleted"
  get_accounts
  erb :"admin/admin_dashboard"
end

get "/admin-dashboard/account-search" do
  set_checks
  search_term = params[:account_search_field]
  @accounts = []

  # Check which tab is chosen
  all_customers = Customer.where(AccountStatus: session[:selected_tab]).all
  all_customers += Employee.where(AccountStatus: session[:selected_tab]).all
  puts all_customers.length

  if search_term.nil? || search_term.empty?
    @accounts = all_customers
  else
    @accounts = all_customers.select do |customer|
      customer[:Name].to_s.downcase.include?(search_term.downcase)
    end
  end

  @search_term = search_term
  erb :"admin/admin_dashboard"
end

get '/admin-dashboard/order-search' do
  search_term = params[:order_id_field]
  @search_term = search_term

  if search_term && !search_term.empty?
    @results = Order.where(OrderID: search_term).all 
  else
    @results = []
  end

  erb :'admin/admin_view_orders'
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

get "/filter-accounts" do
    # Gets current checkbox status
    @customer_check = params.fetch("customer_check", nil)
    @manager_check = params.fetch("manager_check", nil)
    @admin_check = params.fetch("admin_check", nil)
    @barista_check = params.fetch("barista_check", nil)

    @accounts = []

    if @customer_check == "on"
      @accounts += Customer.where(AccountStatus: session[:selected_tab]).all
    end

    if @manager_check == "on"
      @accounts += Employee.where(Role: "Manager",
      AccountStatus: session[:selected_tab]).all
    end

    if @admin_check == "on"
      @accounts += Employee.where(Role: "Admin",
      AccountStatus: session[:selected_tab]).all
    end

    if @barista_check == "on"
      @accounts += Employee.where(Role: "Barista",
      AccountStatus: session[:selected_tab]).all
    end
    erb :"admin/admin_dashboard"
end

# get "sort-accounts" do
# end

def set_checks
  @customer_check = "on"
  @manager_check = "on"
  @admin_check = "on"
  @barista_check = "on"
end

def get_accounts
  @accounts = Customer.where(AccountStatus: session[:selected_tab]).all
  @accounts += Employee.where(AccountStatus: session[:selected_tab]).all
end
