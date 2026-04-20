get "/admin-user-detail-page" do
  @selected_account_id = params.fetch("account_id","")
  @account_type = params.fetch("account_type","").strip
  setup_user_detail

  if session[:selected_tab] == "activity_logs"
    redirect "/admin-user-detail-page/activity-logs?account_type=#{@account_type}"
  elsif session[:selected_tab] == "history"
    redirect "/admin-user-detail-page/history?account_type=#{@account_type}"
  elsif session[:selected_tab] == "orders"
    redirect "/admin-user-detail-page/order-logs?account_type=#{@account_type}"
  else
    redirect "/admin-user-detail-page/activity-logs?account_type=#{@account_type}"
  end
end

get "/admin-user-detail-page/activity-logs" do
  @logs = []
  account_type = params.fetch("account_type","").strip
  session[:selected_tab] = "activity_logs"
  @selected_account = get_account(account_type, session[:selected_account_id])

  @logs << @selected_account.LastLoginTime
  @logs << @selected_account.AccountCreationDate
  erb :"admin/admin_user_details"
end

get "/admin-user-detail-page/history" do
  account_type = params.fetch("account_type","").strip
  session[:selected_tab] = "history"
  @selected_account = get_account(account_type, session[:selected_account_id])
  @logs = []
  redirect "/admin-user-detail-page?account_type=#{account_type}"
end

get "/admin-user-detail-page/order-logs" do
  account_type = params.fetch("account_type","").strip
  session[:selected_tab] = "orders"
  @selected_account = get_account(account_type, session[:selected_account_id])
  @logs = []
  redirect "/admin-user-detail-page?account_type=#{account_type}"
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

# Helpers
def setup_user_detail
  if !@selected_account_id.empty?
    session[:selected_account_id] = @selected_account_id
    session[:reset_password] = false
  end
end
# Reminder to make the user details controller like the dashboard