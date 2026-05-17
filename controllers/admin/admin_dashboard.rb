require 'bcrypt'

get "/admin-dashboard" do

  secure_dashboard("admin")

  # Return all accounts in db
  accounts = Customer.all
  accounts += Employee.all

  accounts.each do |account|
    # Suspend all accounts inactive for over 6 months
    if account.AccountStatus == "open" && account.LastLoginTime.to_date < Date.today << 6
      account.suspend_account
    # Remove all accounts from database deleted over 1 month ago
    elsif account.AccountStatus == "deleted" && account.LastLoginTime.to_date < Date.today << 1
      account.permanently_delete
    end
  end

  #Redirect to correct tab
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
  search_term = params[:account_search_field].to_s.strip
  @accounts = []

  # Get all customers depending on selected tab
  all_customers = Customer.where(AccountStatus: session[:selected_tab]).all
  all_customers += Employee.where(AccountStatus: session[:selected_tab]).all

  if search_term.nil? || search_term.empty?
    @accounts = all_customers
  else
    #Get all accounts with name matching search term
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
    @results = Order.where(OrderID: search_term)
  else
    @results = Order.all
  end

  erb :'admin/admin_view_orders'
end

get "/create-employee-account" do
  erb :"admin/admin_create_employee_account"
end

post "/create-employee-account/submit" do
  account_type = params.fetch("data-type", "").to_s.strip
  username = params.fetch("data-username", "").to_s.strip
  email = params.fetch("data-email", "").to_s.strip

  redirect "/create-employee-account" if email.empty? || username.empty? || account_type.empty?
  password = Employee.encrypt_password("password")

  DB[:employees].insert(
    Name: username,
    Email: email,
    Password: password,
    Role: account_type,
    AccountCreationDate: Time.now,
    AccountStatus: "open",
    LastLoginTime: Time.now
  )

  redirect "/admin-dashboard"
end

post "/admin/orders/update" do
  total_cost = params[:'TotalCostData']
  order_status = params[:'OrderStatusData']
  order_ID = params[:'order_id_data']

  Order[order_ID].update(TotalCost: total_cost, OrderStatus: order_status)
  
  redirect "/admin-dashboard/order-search"
end 

get "/admin-orders" do
  erb :"admin/admin_view_orders"
end

get "/customer-issues" do
  status = params[:status]

  @admin_tickets = DB[:HelpTickets]
    .where(AssignedQueue: "Admin")

  if status && status != ""
    @admin_tickets = @admin_tickets.where(TicketStatus: status)
  end

  @admin_tickets = @admin_tickets
    .order(Sequel.desc(:CreatedAt))
    .all

  erb :"admin/customer_issues"
end

post "/admin/help-tickets/update-status" do
  ticket_id = params[:ticket_id]
  ticket_status = params[:ticket_status]

  DB[:HelpTickets]
    .where(TicketID: ticket_id.to_i)
    .update(TicketStatus: ticket_status)

  redirect "/customer-issues"
end

post "/filter-accounts" do
    # Gets current checkbox status
    @customer_check = params.fetch("customer_check", nil)
    @manager_check = params.fetch("manager_check", nil)
    @admin_check = params.fetch("admin_check", nil)
    @barista_check = params.fetch("barista_check", nil)

    @accounts = []

    # Filter acccounts based on checkboxes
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

get "/suspend" do
  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  account = get_account(account_type, id)
  if !account.nil? && account.valid?
    account.suspend_account
    account.save_changes
  end

  redirect "/admin-dashboard"
end

# Re open account after suspension/deletion
get "/reactivate" do
  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  account = get_account(account_type, id)
  if !account.nil? && account.valid?
    account.reactivate_account
    puts account.AccountStatus
    account.save_changes
  end

  redirect "/admin-dashboard"
end

get "/delete" do
  id = params.fetch("id","").strip
  account_type = params.fetch("account_type","").strip

  account = get_account(account_type, id)
  if !account.nil? && account.valid?
    account.delete_account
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

#Suspend/delete/reactivate multiple accounts at once
post "/admin-dashboard/modify-all-selected" do
  accounts_checked = params.fetch("accounts",[])
  action = params.fetch("action","").strip

  # Go through each chceked account
  accounts_checked.each do |account_info|
    id, account_type = account_info.split("/") if !account_info.nil?
    account = get_account(account_type, id)
    
    #Complete correct action
    if !account.nil? && account.valid?
      if action == "suspend"
        account.suspend_account
      elsif action == "delete"
        account.delete_account
      elsif action == "reactivate" || action == "restore"
        account.reactivate_account
      end
     account.save_changes
    end
    
  end
  session[:select_multiple] = false
  session[:all_checked] = false
  redirect "/admin-dashboard"
end

# Helpers
def set_checks
  @customer_check = "on"
  @manager_check = "on"
  @admin_check = "on"
  @barista_check = "on"
end

# Returns all accounts for the selected tab
def get_accounts
  @accounts = Customer.where(AccountStatus: session[:selected_tab]).all
  @accounts += Employee.where(AccountStatus: session[:selected_tab]).all
end
