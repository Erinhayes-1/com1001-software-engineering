get "/barista-dashboard/outgoing-orders" do
    erb :outgoing_orders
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

get "/refund-requests/outgoing-orders" do
     erb :outgoing_orders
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

get "/customer-search/outgoing-orders" do
    erb :outgoing_orders
end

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

get "/outgoing-orders/customer-search" do
    erb :barista_customer_search
end

get "/landing-page" do
    erb :all_user_landing_page
end



