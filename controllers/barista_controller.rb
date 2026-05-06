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
        order = Order.where(OrderID: r.OrderID).first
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
def handle_customer_search(search_term)
    @search_term = search_term

    #fetch data from db
    #use join to get most recent order date for each customer
    query = Customer.left_join(:Loyalty, CustomerID: :CustomerID)
                    .left_join(:Orders, CustomerID: :CustomerID)
                    .select_all(:Customers)
                    .select_append(
                        Sequel[:Loyalty][:StampCount],
                        Sequel[:Loyalty][:LoyaltyID],
                        Sequel[:Loyalty][:Discount],
                        Sequel.function(:max, Sequel[:Orders][:OrderDate]).as(:last_order)
                        )
                    .group(Sequel[:Customers][:CustomerID],
                           Sequel[:Loyalty][:LoyaltyID],
                           Sequel[:Loyalty][:StampCount],
                           Sequel[:Loyalty][:Discount])

    #handle add stamp logic
     if params[:add_stamp_trigger] == "true" && params[:customer_id]
        add_stamp(params[:customer_id].to_i)
     end
                  
    @customers = if @search_term.nil? || @search_term.strip.empty?
                    #show all if no search
                    query.all
                else
                    #search by name or loyalty number
                    query.where(Sequel.ilike(Sequel[:Customers][:Name], "%#{@search_term}%"))
                         .or(Sequel.ilike(Sequel[:Loyalty][:LoyaltyID].cast(String), "%#{@search_term}%"))
                         .all
                end
    #normalise search term
    if @customers.any? && search_term && !search_term.strip.empty?
        match = @customers.find { |c| c[:Name] && c[:Name].downcase.include?(@search_term.downcase)}
        @search_term = match[:Name] if match
    end
    erb :"barista/barista_customer_search"
end

def add_stamp(customer_id)
    loyalty = Loyalty[customer_id]

    #handling if there is no loyalty for a customer, 
    return if loyalty.nil? 
       
    #add one stamp 
    new_stamp_count = loyalty.StampCount.to_i + 1
    #if 10 stamps reached, reset and add 5.00 to balance
    if new_stamp_count >= 10
        loyalty.update(
            StampCount: 0,
            Discount: loyalty.Discount.to_f + 5.0
        )
    else
        loyalty.update(
            StampCount: new_stamp_count
        )
    end
end


get "/barista-dashboard/customer-search" do
    handle_customer_search(params[:customer_text_field])
end

get "/refund-requests/customer-search" do
    handle_customer_search(params[:customer_text_field])
end

get "/outgoing-orders/customer-search" do
    handle_customer_search(params[:customer_text_field])
end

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