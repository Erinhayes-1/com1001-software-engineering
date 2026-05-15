# ALL ROUTES - REFUND REQUESTS
# helper method for refund requests
def handle_refund_requests
    sort_barista_tickets
    calculate_ticket_days_elapsed
    sort_barista_tickets
     
    erb :"barista/refund_requests"
end

def sort_barista_tickets
    status = params[:status]

    @barista_tickets = DB[:HelpTickets]
        .where(AssignedQueue: "Barista")

    if status && status != ""
        @barista_tickets = @barista_tickets.where(TicketStatus: status)
    end

    @barista_tickets = @barista_tickets
        .order(Sequel.desc(:CreatedAt))
        .all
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

post "/refund-requests/update-status" do
    ticket_id = params[:ticket_id]
    ticket_status = params[:ticket_status]

    DB[:HelpTickets]
        .where(TicketID: ticket_id.to_i)
        .update(TicketStatus: ticket_status)

    redirect "/barista-dashboard/refund-requests"
end


