get "/customer-help" do
    erb :customer_help
end

post "/customer-help" do
    customer_id = session[:customer_id]
    issue_type = params[:issue_type]
    related_order_id = params[:related_order_id]
    query_text = params[:query_text]
    return_method = params[:return_method]

    assigned_queue = issue_type == "Refund" ? "Barista" : "Admin"

    if issue_type == "Refund" 

        if related_order_id.nil? || related_order_id == ""
            @error = "Please enter an order ID for refund requests."
            return erb:customer_help
        end

        order = DB[:Orders]
            .where(OrderID: related_order_id.to_i, CustomerID: customer_id)
            .first

        if order.nil?
            @error = "No matching order found for your account."
            return erb :customer_help
        end

        has_bean = DB[:OrderItems]
            .join(:Items, ItemID: :ItemID)
            .where(OrderID: related_order_id.to_i, Category: "Bean")
            .count > 0

        has_drink = DB[:OrderItems]
            .join(:Items, ItemID: :ItemID)
            .where(OrderID: related_order_id.to_i, Category: "Drink")
            .count > 0

        if has_drink
            @error = "Drinks cannot be refunded, only beans are eligible for refunds"
            return erb :customer_help
        end

        external_tracking_id = nil

        if return_method == "Postal return"
            external_tracking_id = "TRK-" + rand(100000..999999).to_s
        end

        refund_id = DB[:Refunds].insert(
            OrderID: related_order_id.to_i,
            CustomerID: customer_id,
            ExternalTrackID: external_tracking_id,
            RefundAmount: order[:TotalCost].to_f,
            Reason: query_text,
            RefundStatus: "Pending",
            RefundDate: Time.now
        )

        @refund_id = refund_id
        @external_tracking_id = external_tracking_id

    else

        return_label = params[:return_label] if params[:return_label] && !params[:return_label].empty?

        ticket_id = DB[:HelpTickets].insert(
            CustomerID: session[:customer_id],
            QueryText: query_text,
            IssueType: issue_type,
            AssignedQueue: assigned_queue,
            RelatedOrderID: related_order_id,
            ReturnMethod: return_method,
            ReturnLabel: return_label,
            ExternalTrackingID: external_tracking_id,
            TicketStatus: "Open"
        )

        @ticket_id = ticket_id
        @assigned_queue = "Admin"

    end

    erb :customer_help
end