# ALL ROUTES - REFUND REQUESTS
# helper method for refund requests
def handle_refund_requests
    update_refund_status
    filtering_refunds
    calculate_days_elapsed
    sort_barista_tickets
     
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
         @all_refunds = Refund.all.select { |r| r.RefundStatus == params[:status]}
    else
        @all_refunds = Refund.all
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

def sort_barista_tickets
    status = pararms[:status]

    @barista_tickets = DB[:HelpTickets]
        .where(AssignedQueue: "Barista")

    if status && status != ""
        @barista_tickets = @barista_tickets.where(TicketStatus: status)
    end

    @barista_tickets = @barista_tickets
        .order(Sequel.desc(:CreatedAt))
        .all
end

def update_status 
    ticket_id = params[:ticket_id]
    ticket_status = params[:ticket_status]

    DB[:HelpTickets]
        .where(TicketID: ticket_id)
        .update(TicketStatus: ticket_status)

    redirect "/barista-dashboard/refund-requests"
end

#paths
get "/outgoing-orders/refund-requests" do
    handle_refund_requests
end

get "/barista-dashboard/refund-requests" do
    handle_refund_requests
end


