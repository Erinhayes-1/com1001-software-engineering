enable :sessions

# ALL ROUTES - OUTGOING ORDERS DASHBOARD
get "/barista-dashboard/outgoing-orders" do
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
    erb :outgoing_orders
end

get "/refund-requests/outgoing-orders" do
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
    erb :outgoing_orders
end

get "/customer-search/outgoing-orders" do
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
    erb :outgoing_orders
end



# ALL ROUTES - REFUND REQUESTS
get "/outgoing-orders/refund-requests" do
    if params[:refund_id] && !params[:refund_id].empty?
        DB[:Refunds]
            .where(RefundID: params[:refund_id].to_i)
            .update(RefundStatus: params[:refund_status])
    end
     if params[:status] && !params[:status].empty?
         @all_refunds = Refund.all.select { |r| r.RefundStatus == params[:status]}
    else
        @all_refunds = Refund.all
    end
    erb :refund_requests
end

get "/barista-dashboard/refund-requests" do
    if params[:refund_id] && !params[:refund_id].empty?
        DB[:Refunds]
            .where(RefundID: params[:refund_id].to_i)
            .update(RefundStatus: params[:refund_status])
    end
    if params[:status] && !params[:status].empty?
        @all_refunds = Refund.all.select { |r| r.RefundStatus == params[:status]}
    else
        @all_refunds = Refund.all
    end
    erb :refund_requests
end

get "/barista-dashboard/customer-search" do
    erb :barista_customer_search
end




get "/refund-requests/customer-search" do
    erb :barista_customer_search
end

get "/barista-dashboard" do
    erb :barista_dashboard
end

get "/customer-search/refund-requests" do
     if params[:refund_id] && !params[:refund_id].empty?
        DB[:Refunds]
            .where(RefundID: params[:refund_id].to_i)
            .update(RefundStatus: params[:refund_status])
    end
     if params[:status] && !params[:status].empty?
         @all_refunds = Refund.all.select { |r| r.RefundStatus == params[:status]}
    else
        @all_refunds = Refund.all
    end
    erb :refund_requests
end



get "/outgoing-orders/customer-search" do
    erb :barista_customer_search
end

get "/landing-page" do
    erb :all_user_landing_page
end


 