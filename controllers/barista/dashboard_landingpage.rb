
# MISC
get "/landing-page" do
    erb :all_user_landing_page
end

# Barista Dashboard
 get "/barista-dashboard" do
    @instore_orders = []
    @instore_orders = Order.all.select {|o| o.OrderType == 'In-Store'}
    @outgoing_orders = Order.all.select { |o| o.OrderType == 'Online' && o.OrderStatus == "To Fulfil" }
    @refund_requests = Refund.all.select { |r| r.RefundStatus == 'Pending'}

    erb :"barista/barista_dashboard"
end