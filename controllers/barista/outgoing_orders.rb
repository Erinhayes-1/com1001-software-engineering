enable :sessions

# ALL ROUTES - OUTGOING ORDERS DASHBOARD
# helper method for shared outgoing orders logic
def handle_outgoing_orders
    generate_label
    load_online_orders

    erb :"barista/outgoing_orders"
end

#handles updating an order's status when barista changes the dropdown
def update_order_status 
    return unless params[:order_id] && !params[:order_id].empty?

    DB[:Orders]
      .where(OrderID: params[:order_id].to_i)
      .update(OrderStatus: params[:order_status])
end

#handles generate label button and logic
def generate_label
    return unless params[:generate_label_trigger] == "true" && params[:order_id]

    order_id = params[:order_id].to_i
    existing_order = Order.where(OrderID: order_id).first

        #only generate if order exists and doesn't already have a tracking ID
        #ensures no duplicates
        if existing_order && existing_order[:TrackingID].nil?
            loop do
                @random_tracking = "ON#{rand(10000000...999999999)}UK"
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

#loads the list of online orders on the dashboad
def load_online_orders
    if params[:order_status_list] && !params[:order_status_list].empty?
        #only orders matching that status are shown
        @online_orders = Order.all.select do |o|
         o.OrderType == 'Online' && o.OrderStatus == params[:order_status_list]
       end
    else
        #if no filter selected, show all orders
        @online_orders = Order.all.select { |o| o.OrderType == 'Online'}
    end
end

#paths
get "/barista-dashboard/outgoing-orders" do
   handle_outgoing_orders
end

get "/customer-search/outgoing-orders" do
    handle_outgoing_orders
end

get "/refund-requests/outgoing-orders" do
    handle_outgoing_orders
end

#posr routes for updating status
post "/barista-dashboard/outgoing-orders/update-status" do
    update_order_status
    redirect back
end