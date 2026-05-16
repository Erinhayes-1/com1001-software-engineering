get "/admin-log-details" do
  id = params.fetch("log_id", nil)
  session[:log_type] = params.fetch("log_type", nil)

  #Get correct log based on session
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

get "/admin-log-details/update-payment" do
  id = params.fetch("log_id", nil)
  @payment = Payment[id]
  erb :"admin/update_payment"
end

#Update payment status and method based on user input
post "/update-payment" do
  id = params.fetch("payment_id", nil)
  status = params.fetch("status", "").to_s
  method = params.fetch("method", "").to_s

  payment = Payment[id]

  payment.PaymentStatus = status
  payment.PaymentMethod = method
  payment.save
  redirect "/admin-log-details?log_id=#{payment.PaymentID}&log_type=payment"
end


get "/admin-log-details/update-refund" do
  id = params.fetch("log_id", nil)
  @refund = Refund[id]
  erb :"admin/update_refund"
end

#Update refund status and reason based on user input
post "/update-refund" do
  id = params.fetch("refund_id", nil)
  status = params.fetch("status", "").to_s
  @reason = params.fetch("reason", "").to_s.strip

  refund = Refund[id]

  refund.RefundStatus = status

  if status == "Refunded"
    refund.RefundDate = Date.Today
  end

  if !@reason.nil? && !@reason.empty?
    refund.Reason = @reason
  end

  refund.save
  redirect "/admin-log-details?log_id=#{refund.RefundID}&log_type=refund"
end