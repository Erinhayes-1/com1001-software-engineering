get "/" do

    customer_id = session[:customer_id] || 1

    if logged_in?
        @user_type = session[:user_type]

        case @user_type
        when "admin"
            redirect "/admin-dashboard/admin-open-accounts"
        when "manager"
            redirect "/manager-dashboard"
        when "barista"
            redirect "/barista-dashboard"
        else
            puts "Error, role is not correct"
        end
    end

    if session[:customer_id]
        loyalty = DB[:Loyalty]
            .where(CustomerID: customer_id)
            .first

        @stamp_count = loyalty ? loyalty[:StampCount].to_i : 0
        @logged_in = true
    
    else

        @stamp_count = nil
        @logged_in = false
    end

    erb :all_user_landing_page
end

get "/customer-help" do
    erb :customer_help
end

post "/customer-help" do
    customer_id = session[:customer_id]
    issue_type = params[:issue_type]
    related_order_id = params[:related_order_id]
    query_text = params[:query_text]
    return_method = params[:return_method]


    #route issues to either barista or admin side
    assigned_queue = 
        if issue_type == "Refund"
            "Barista"
        else
            "Admin"
        end

    if issue_type == "Refund" && related_order_id && related_order_id != ""
        has_bean = DB[:OrderItems]
            .join(:Items, ItemID: :ItemID)
            .where(OrderID: related_order_id.to_i, Category: "Bean")
            .count > 0

        has_drink = DB[:OrderItems]
            .join(:Items, ItemID: :ItemID)
            .where(OrderID: related_order_id.to_i, Category: "Drink")
            .count > 0

        if has_bean && !has_drink
            @error = "Beans cannot be refunded, only drinks are eligible for refunds"
            return erb :customer_help
        end
    end

    return_label = nil
    external_tracking_id = nil

    if issue_type == "Refund" && return_method == "Postal"
        return_label = "RET-" + rand(100000..999999).to_s
        external_tracking_id = "TRK-" + rand(100000..999999).to_s
    end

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
    @assigned_queue = assigned_queue
    @return_label = return_label
    @external_tracking_id = external_tracking_id

    erb :customer_help
end


#THESE ARE HERE TO SHOW STAMP COUNT WORKS IN SCRUM MEETING DELETE AFTER IF I FORGOT - Matthew :)
get "/fake-customer-login" do
    session[:customer_id] = 1
    redirect "/"
end

get "/fake-logout" do
    session.clear
    redirect "/"
end