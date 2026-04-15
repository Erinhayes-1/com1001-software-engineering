get "/admin-dashboard" do
  if session[:selected_tab] == "open"
    redirect "/admin-dashboard/admin-open-accounts"
  elsif session[:selected_tab] == "suspended"
    redirect "/admin-dashboard/admin-suspended-accounts"
  elsif session[:selected_tab] == "deleted"
    redirect "/admin-dashboard/admin-deleted-accounts"
  else
    redirect redirect "/admin-dashboard/admin-open-accounts"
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

get "/suspend" do

  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  # Suspend customer account
  if account_type == "customer"
    if Customer.id_exists?(id)
      customer = Customer[id]
      customer.suspend_account

      if customer.valid?
        customer.save_changes
      end
    end

  # Suspend employee account
  elsif account_type == "employee"
    if Employee.id_exists?(id)
      employee = Employee[id]
      employee.suspend_account

      if employee.valid?
        employee.save_changes
      end
    end
  end

  redirect "/admin-dashboard"
end

# Re open account after suspension
get "/reactivate" do

  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  # Restore customer account
  if account_type == "customer"
    if Customer.id_exists?(id)
      customer = Customer[id]
      customer.reactivate_account

      if customer.valid?
        customer.save_changes
      end
    end

  # Restore employee account
  elsif account_type == "employee"
    if Employee.id_exists?(id)
      employee = Employee[id]
      employee.reactivate_account

      if employee.valid?
        employee.save_changes
      end
    end
  end

  redirect "/admin-dashboard"
end

get "/delete" do

  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  # Delete customer account
  if account_type == "customer"
    if Customer.id_exists?(id)
      customer = Customer[id]
      customer.delete_account

      if customer.valid?
        customer.save_changes
      end
    end

  # Delete employee account
  elsif account_type == "employee"
    if Employee.id_exists?(id)
      employee = Employee[id]
      employee.delete_account

      if employee.valid?
        employee.save_changes
      end
    end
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
        customer = Customer[id]
        if action == "suspend"
          customer.suspend_account
        elsif action == "delete"
          customer.delete_account
        elsif action == "reactivate" || action == "restore"
          customer.reactivate_account
        end

        if customer.valid?
          customer.save_changes
        end
      end

    # Suspend employee account
    elsif account_type == "employee"
      if Employee.id_exists?(id)
        employee = Employee[id]
        if action == "suspend"
          employee.suspend_account
        elsif action == "delete"
          employee.delete_account
        elsif action == "reactivate" || action == "restore"
          employee.reactivate_account
        end

        if employee.valid?
          employee.save_changes
        end

      end
    end
  end
  session[:select_multiple] = false
  redirect "/admin-dashboard"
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
