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
        existing_order = DB[:Orders].where(OrderID: order_id).first
         if existing_order && existing_order[:TrackingID].nil?
            loop do
                @random_tracking = rand(60009...61000)
                break unless DB[:Orders].where(TrackingID: @random_tracking).first
            end
    
            # update the database
            DB[:Orders].where(OrderID: order_id).update(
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



# ALL ROUTES - REFUND REQUESTS
# helper method for refund requests
def handle_refund_requests
    # handle status update from dropdown
    # ensures it updates db
    if params[:refund_id] && !params[:refund_id].empty? && params[:manual_update] == "true"
        DB[:Refunds]
            .where(RefundID: params[:refund_id].to_i)
            .update(RefundStatus: params[:refund_status])
    end

    # filtering logic
    # if status filter selected, only show matching refunds
     if params[:status] && !params[:status].empty?
         @all_refunds = Refund.all.select { |r| r.RefundStatus == params[:status]}
    else
        @all_refunds = Refund.all
    end

    # days elapsed between order date and refund request date
    #hash needed to store the days difference for each refund
    @days_elapsed = {}

    # 14 day validation loop
    @all_refunds.each do |r|
        # get the associated order
        order = DB[:Orders].where(OrderID: r.OrderID).first
        # prevent controller from crashing if refund points to an order that doesn't exist
        next unless order

        # convert dates to objects to calc difference
        begin
            order_date = DateTime.parse(order[:OrderDate].to_s)
            refund_date = DateTime.parse(r[:RefundDate].to_s)
        rescue ArgumentError
            next #skip if date is invalid
        end

        # calc difference
        days_diff = (refund_date - order_date).to_i

        # store
        @days_elapsed[r.RefundID] = days_diff

        # if refund request is older than 14 days from order date, automatically set status 
        # to rejected
        if days_diff > 14 && r.RefundStatus != "Rejected"
            DB[:Refunds].where(RefundID: r.RefundID)
                        .update(RefundStatus: "Rejected")
        end
    end

    erb :"barista/refund_requests"
end

get "/outgoing-orders/refund-requests" do
    handle_refund_requests
    erb :"barista/refund_requests"
end

get "/barista-dashboard/refund-requests" do
    handle_refund_requests
    erb :"barista/refund_requests"
end

get "/customer-search/refund-requests" do
  handle_refund_requests
  erb :"barista/refund_requests"
end


#ALL ROUTES - CUSTOMER SEARCH
# Helper method
def handle_customer_search 
    erb :"barista/barista_customer_search"
end

get "/barista-dashboard/customer-search" do
    erb :"barista/barista_customer_search"
end

get "/refund-requests/customer-search" do
    erb :"barista/barista_customer_search"
end

get "/outgoing-orders/customer-search" do
    erb :"barista/barista_customer_search"
end

# MISC
get "/landing-page" do
    erb :all_user_landing_page
end

 get "/barista-dashboard" do
    @instore_orders = []
    @instore_orders = Order.all.select {|o| o.OrderType == 'In-Store'}
    @outgoing_orders = Order.all.select { |o| o.OrderType == 'Online' && o.OrderStatus == "To Fulfil" }
    @refund_requests = Refund.all.select { |r| r.RefundStatus == 'Pending'}

    erb :"barista/barista_dashboard"
end