
# MISC
get "/landing-page" do
    erb :all_user_landing_page
end

# Barista Dashboard
 get "/barista-dashboard" do
    #secure_dashboard("barista")

    @instore_orders = []
    @instore_orders = Order.all.select {|o| o.OrderType == 'In-Store'}
    @outgoing_orders = Order.all.select { |o| o.OrderType == 'Online' && o.OrderStatus == "To Fulfil" }
    @refund_requests = Refund.all.select { |r| r.RefundStatus == 'Pending'}
    @total_free_coffees = @instore_orders.count { |o| o.DiscountApplied == true}
    @stocks = Stock.all

    erb :"barista/barista_dashboard"
end

post "/barista-dashboard/mark-out-of-stock" do
  #handle out of stock
    DB[:Stocks]
        .where(ItemID: params[:item_id].to_i)
        .update(StockNum: 0)
    redirect "/barista-dashboard"

end