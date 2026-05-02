get "/admin-log-details" do
  id = params.fetch("log_id", nil)
  session[:log_type] = params.fetch("log_type", nil)
  case session[:log_type]
  when "order"
    @log = Order.where(OrderID: id)
    erb :"admin/admin_log_details/order"
  when "refund"
    @log = Refund[id]
    erb :"admin/admin_log_details"
  when "payemnt"
    @log = Payment.where(PaymentID: id)
    erb :"admin/admin_log_details_payment"
  end
end