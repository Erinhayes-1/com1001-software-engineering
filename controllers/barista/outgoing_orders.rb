enable :sessions

# ALL ROUTES - OUTGOING ORDERS DASHBOARD
# helper method for shared outgoing orders logic
def handle_outgoing_orders
     #handle the update changes
    if params[:order_id] && !params[:order_id].empty?
        DB[:Orders]
            .where(OrderID: params[:order_id].to_i)
            .update(OrderStatus: params[:order_status])
    end

    # handle the generate label button
    if params[:generate_label_trigger] == "true" && params[:order_id]
        order_id = params[:order_id].to_i

    #check if it already has an ID to prevent double-generation on refresh
        existing_order = Order.where(OrderID: order_id).first
         if existing_order && existing_order[:TrackingID].nil?
            loop do
                @random_tracking = rand(60009...61000)
                break unless Order.where(TrackingID: @random_tracking).first
            end
    
            # update the database
            Order.where(OrderID: order_id).update(
                TrackingID: @random_tracking,
                OrderStatus: 'Ready to Ship'
            )
            # show success message once tracking ID created
            @success_message = "Label generated (# #{@random_tracking}). Status moved to Ready To Ship.
                                Customer has been notified."
        end
    end

     if params[:order_status_list] && !params[:order_status_list].empty?
        @online_orders = Order.all.select { |o| o.OrderType == 'Online' && o.OrderStatus == params[:order_status_list]}
    else
        @online_orders = Order.all.select { |o| o.OrderType == 'Online'}
    end
    erb :"barista/outgoing_orders"
end

get "/barista-dashboard/outgoing-orders" do
   handle_outgoing_orders
   erb :"barista/outgoing_orders" 
end

get "/customer-search/outgoing-orders" do
    handle_outgoing_orders
    erb :"barista/outgoing_orders"
end

get "/refund-requests/outgoing-orders" do
    handle_outgoing_orders
    erb :"barista/outgoing_orders"
end