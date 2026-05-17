get "/admin-user-detail-page" do
  @selected_account_id = params.fetch("account_id","")
  @account_type = params.fetch("account_type","").strip
  setup_user_detail

  #Redirect to correct tab
  if session[:selected_tab] == "refunds"
    redirect "/admin-user-detail-page/refund-logs?account_type=#{session[:account_type]}"
  elsif session[:selected_tab] == "payments"
    redirect "/admin-user-detail-page/payments?account_type=#{session[:account_type]}"
  elsif session[:selected_tab] == "orders"
    redirect "/admin-user-detail-page/order-logs?account_type=#{session[:account_type]}"
  else
    redirect "/admin-user-detail-page/refund-logs?account_type=#{session[:account_type]}"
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

post "/admin-user-detail-page/payments/search" do
  search_term = params[:payment_search_field].to_s.strip
  #Start with no payments in hash set logs
  @logs = {payments: []}

  all_payments = get_logs

  if search_term.nil? || search_term.empty?
    @logs = all_payments
  else
    #Add all logs that match search term
    if !all_payments[:payments].nil?
      all_payments[:payments].each do |payment|
        if payment.PaymentID.to_s.include?(search_term.to_s)
          @logs[:payments] << payment
        end
      end
    end
  end

  @search_term = search_term
  erb :"admin/admin_user_details"
end

get "/admin-user-detail-page/order-logs" do
  session[:selected_tab] = "orders"
  @logs = get_logs
  erb :"admin/admin_user_details"
end

get "/reset-password" do

  #Get account
  if session[:account_type] == "customer"
    selected_account = Customer[session[:selected_account_id]]
  elsif session[:account_type] == "employee"
    selected_account = Employee[session[:selected_account_id]]
  end

  if selected_account && selected_account.valid?
    selected_account.Password = Customer.encrypt_password("password")
    selected_account.save_changes
  end
  session[:reset_password] = true

  redirect "/admin-user-detail-page?account_type=#{session[:account_type]}"
end

get "/view-manager" do
  redirect "/manager-dashboard"
end

get "/view-barista" do
  redirect "/barista-dashboard"
end

# Helpers

#Setup sessions for user detail
def setup_user_detail
  if !@selected_account_id.empty?
    session[:selected_account_id] = @selected_account_id
    session[:reset_password] = false
  end

  if !@account_type.empty?
    session[:account_type] = @account_type
  end

end

def get_logs()
  #Empty hash set for logs
  logs = {}
  @selected_account = get_account(session[:account_type], session[:selected_account_id])
  orders = Order.where(CustomerID: session[:selected_account_id]).all

  #Add correct logs based on selected tab
  if session[:selected_tab] == "orders"
    logs[:orders] = orders

  elsif session[:selected_tab] == "refunds"
    logs[:refunds] = Refund.where(CustomerID: session[:selected_account_id]).all

  elsif session[:selected_tab] == "payments"
    logs[:payments] = []
    orders.each do |order|
      id = order.OrderID
      logs[:payments] += Payment.where(OrderID: id).all
    end
  end

  return logs
end
