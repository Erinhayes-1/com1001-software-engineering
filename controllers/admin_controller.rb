# Admin dashboard
get "/admin-dashboard" do
  session[:reset_password] = false
  if session[:selected_tab] == "open"
    redirect "/admin-dashboard/admin-open-accounts"
  elsif session[:selected_tab] == "suspended"
    redirect "/admin-dashboard/admin-suspended-accounts"
  elsif session[:selected_tab] == "deleted"
    redirect "/admin-dashboard/admin-deleted-accounts"
  else
    redirect "/admin-dashboard/admin-open-accounts"
  end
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

post "/admin-dashboard/account-search" do
  set_checks
  search_term = params[:account_search_field]
  @accounts = []

  # Check which tab is chosen
  all_customers = Customer.where(AccountStatus: session[:selected_tab]).all
  all_customers += Employee.where(AccountStatus: session[:selected_tab]).all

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

get "/admin-log-details" do
  erb :"admin/admin_log_details"
end

get "/create-employee-account" do
  erb :"admin/admin_create_employee_account"
end

get "/admin-orders" do
  erb :"admin/admin_view_orders"
end

post "/filter-accounts" do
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

# post "sort-accounts" do
# end

get "/suspend" do
  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  account = get_account(account_type, id)
  if account.valid?
    account.suspend_account
  end

  if account.valid?
    account.save_changes
  end

  redirect "/admin-dashboard"
end

# Re open account after suspension
get "/reactivate" do
  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  account = get_account(account_type, id)
  if account.valid?
    account.reactivate_account
  end

  if account.valid?
    account.save_changes
  end

  redirect "/admin-dashboard"
end

get "/delete" do
  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  account = get_account(account_type, id)
  if account.valid?
    account.delete_account
  end

  if account.valid?
    account.save_changes
  end

  redirect "/admin-dashboard"
end

get "/select-multiple" do
  session[:select_multiple] = true
  redirect "/admin-dashboard"
end

get "/select-all" do
  session[:all_checked] = true
  redirect "/admin-dashboard"
end

get "/de-select-all" do
  session[:all_checked] = false
  redirect "/admin-dashboard"
end

get "/cancel-select-all" do
  session[:select_multiple] = false
  session[:all_checked] = false
  redirect "/admin-dashboard"
end

post "/admin-dashboard/modify-all-selected" do
  accounts_checked = params.fetch("accounts",[])
  action = params.fetch("action","").strip

  accounts_checked.each do |account_info|
    id, account_type = account_info.split("/")
    account = get_account(account_type, id)
      
    if account.valid?
      if action == "suspend"
        account.suspend_account
      elsif action == "delete"
        account.delete_account
      elsif action == "reactivate" || action == "restore"
        account.reactivate_account
      end
    end
    
    if account.valid?
      account.save_changes
    end
  end
  session[:select_multiple] = false
  session[:all_checked] = false
  redirect "/admin-dashboard"
end


# User detail page
get "/admin-user-detail-page" do
  if session[:selected_tab] == "activity_logs"
    redirect "/admin-user-detail-page/activity-logs"
  elsif session[:selected_tab] == "history"
    redirect "/admin-user-detail-page/history"
  elsif session[:selected_tab] == "orders"
    redirect "/admin-user-detail-page/order-logs"
  else
    redirect "/admin-user-detail-page/activity-logs"
  end
  @selected_account_id = params.fetch("account_id","")
  @account_type = params.fetch("account_type","").strip
  setup_user_detail
  puts @account_type
  erb :"admin/admin_user_details"
end

# Helpers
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

def setup_user_detail
  if !@selected_account_id.empty?
    session[:selected_account_id] = @selected_account_id
    session[:reset_password] = false
  end

  @selected_account = get_account(@account_type, session[:selected_account_id])
  # if @account_type == "customer"
  #   @selected_account = Customer[session[:selected_account_id]]
  # elsif account_type == "employee"
  #   @selected_account = Employee[session[:selected_account_id]]
  # end
end
# Reminder to make the user details controller like the dashboard
