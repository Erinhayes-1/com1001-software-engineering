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

get "/admin-user-detail-page" do
  selected_account_id = params.fetch("account_id","")

  if !selected_account_id.empty?
    session[:selected_account_id] = selected_account_id
    session[:reset_password] = false
  end

  account_type = params.fetch("account_type","").strip

  if account_type == "customer"
    @selected_account = Customer[session[:selected_account_id]]
  elsif account_type == "employee"
    @selected_account = Employee[session[:selected_account_id]]
  end
  erb :"admin/admin_user_details"
end

get "/admin-dashboard/account-search" do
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

post "/create-employee-account/submit" do
  account_type = params[:'data-type']
  username = params[:'data-username']
  email = params[:'data-email']
  password = "password"

  DB[:employees].insert(
    Name: username,
    Email: email,
    Password: password,
    Role: account_type,
    AccountCreationDate: Date.current,
    AccountStatus: "open",
    LastLoginTime: Time.now
  )

  redirect "/admin-dashboard"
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

get "/suspend" do
  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  if account_type == "customer"
    if Customer.id_exists?(id)
      account = Customer[id]
    end
  elsif account_type == "employee"
    if Employee.id_exists?(id)
      account = Employee[id]
    end
  end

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

  if account_type == "customer"
    if Customer.id_exists?(id)
      account = Customer[id]
    end
  elsif account_type == "employee"
    if Employee.id_exists?(id)
      account = Employee[id]
    end
  end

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

  if account_type == "customer"
    if Customer.id_exists?(id)
      account = Customer[id]
    end
  elsif account_type == "employee"
    if Employee.id_exists?(id)
      account = Employee[id]
    end
  end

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

get "/admin-dashboard/modify-all-selected" do
  accounts_checked = params.fetch("accounts",[])
  action = params.fetch("action","").strip

  accounts_checked.each do |account_info|
    id, account_type = account_info.split("/")
    # Suspend customer account
    if account_type == "customer"
      if Customer.id_exists?(id)
        account = Customer[id]
      end
    elsif account_type == "employee"
      if Employee.id_exists?(id)
        account = Employee[id]
      end
    end
      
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

get "/reset-password" do
  account_type = params.fetch("account_type","")
  if account_type == "customer"
    selected_account = Customer[session[:selected_account_id]]
  elsif account_type == "employee"
    selected_account = Employee[session[:selected_account_id]]
  end
  session[:reset_password] = true
  if selected_account && selected_account.valid?
    selected_account.Password = Customer.encrypt_password("Password")
    selected_account.save_changes
  end
  redirect "/admin-user-detail-page?account_type=#{account_type}"
end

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
