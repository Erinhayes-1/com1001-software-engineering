# ALL ROUTES - REFUND REQUESTS
# helper method for refund requests
def handle_refund_requests
    @all_refunds = Refund.all

    update_refund_status
    generate_refund_label
    calculate_days_elapsed
    filtering_refunds
     
    erb :"barista/refund_requests"
end

#handle status update from dropdown
#ensures it updates db
def update_refund_status
    return unless params[:refund_id] &&
                  !params[:refund_id].empty? &&
                  params[:manual_update] == "true"

    DB[:Refunds]
            .where(RefundID: params[:refund_id].to_i)
            .update(RefundStatus: params[:refund_status])
end

#filtering logic
#if status filter selected, only show matching refunds
def filtering_refunds 
     if params[:status] && !params[:status].empty?
         @filtered_refunds = @all_refunds.select { |r| r.RefundStatus == params[:status]}
    else
        @filtered_refunds = @all_refunds
    end
end

#calculates the number of days between order date and refund request date
def calculate_days_elapsed
    #hash needed to store the days difference for each refund
    @days_elapsed = {}

    #14 day validation loop
    @all_refunds.each do |r|
        #get the associated order
        order = Order.where(OrderID: r.OrderID).first
        #prevent controller from crashing if refund points to an order that doesn't exist
        next unless order

        #convert dates to objects to calc difference
        begin
            order_date = DateTime.parse(order[:OrderDate].to_s)
            refund_date = DateTime.parse(r[:RefundDate].to_s)
        rescue ArgumentError
            next #skip if date is invalid
        end

        #calc difference
        days_diff = (refund_date - order_date).to_i

        #store
        @days_elapsed[r.RefundID] = days_diff

        #if refund request is older than 14 days from order date, automatically set status 
        #to rejected
        if days_diff > 14 && r.RefundStatus != "Rejected"
            DB[:Refunds].where(RefundID: r.RefundID)
                        .update(RefundStatus: "Rejected")
        end
    end
end

def generate_refund_label 
    return unless params[:generate_refund_label] == "true" && params[:refund_id]
    refund_id = params[:refund_id].to_i
    existing_refund = Refund.where(RefundID: refund_id).first

    #only generate if refund exists and doesnt already have a tracking ID
    if existing_refund && 
        existing_refund[:RefundStatus] == "Approved" && 
        (existing_refund[:ExternalTrackID].nil? || existing_refund[:ExternalTrackID] == 0)
        loop do
            @random_tracking = "RA#{rand(100000000...999999999)}UK"
            break unless Refund.where(ExternalTrackID: @random_tracking).first
        end

        #update db
        Refund.where(RefundID: refund_id).update(
            ExternalTrackID: @random_tracking
        )

        #show the success message
        @success_message = "Return label generated (#{@random_tracking}). Customer has been notified."
    end
end



#paths
get "/outgoing-orders/refund-requests" do
    handle_refund_requests
end

get "/barista-dashboard/refund-requests" do
    handle_refund_requests
end

get "/customer-search/refund-requests" do
  handle_refund_requests
end

