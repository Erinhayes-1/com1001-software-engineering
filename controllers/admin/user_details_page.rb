get "/admin-user-detail-page" do
  @selected_account_id = params.fetch("account_id","")
  @account_type = params.fetch("account_type","").strip
  setup_user_detail

  if session[:selected_tab] == "refunds"
    redirect "/admin-user-detail-page/refund-logs?account_type=#{@account_type}"
  elsif session[:selected_tab] == "payments"
    redirect "/admin-user-detail-page/payments?account_type=#{@account_type}"
  elsif session[:selected_tab] == "orders"
    redirect "/admin-user-detail-page/order-logs?account_type=#{@account_type}"
  else
    redirect "/admin-user-detail-page/refund-logs?account_type=#{@account_type}"
  end
end

get "/admin-user-detail-page/refund-logs" do
  session[:selected_tab] = "refunds"
  @logs = get_logs
  erb :"admin/admin_user_details"
end

get "/admin-user-detail-page/payments" do
  session[:selected_tab] = "payments"
  @logs = get_logs
  erb :"admin/admin_user_details"
end

get "/admin-user-detail-page/order-logs" do
  session[:selected_tab] = "orders"
  @logs = get_logs
  erb :"admin/admin_user_details"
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

def get_logs()
  logs = {}
  puts session[:selected_tab]
  account_type = params.fetch("account_type","").strip
  @selected_account = get_account(account_type, session[:selected_account_id])
  orders = Order.where(CustomerID: session[:selected_account_id]).all
  if session[:selected_tab] == "orders"
    logs[:orders] = orders
    puts "order"
  elsif session[:selected_tab] == "refunds"
    logs[:refunds] = Refund.where(CustomerID: session[:selected_account_id]).all
    puts "refunds"
  elsif session[:selected_tab] == "payments"
    orders.each do |order|
      id = order.OrderID
      logs[:payments] = Payment.where(OrderID: id).all
    end
  end
  return logs
end
