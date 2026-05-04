get "/admin-log-details" do
  id = params.fetch("log_id", nil)
  session[:log_type] = params.fetch("log_type", nil)
  case session[:log_type]
  when "order"
    @log = Order[id]
    erb :"admin/admin_log_details"
  when "refund"
    @log = Refund[id]
    erb :"admin/admin_log_details"
  when "payment"
    @log = Payment[id]
    erb :"admin/admin_log_details"
  end
end