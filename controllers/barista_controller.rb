get "/barista-dashboard" do
    erb :barista_dashboard
end

get "/barista-dashboard/outgoing-orders" do
    erb :outgoing_orders
end

get "/barista-dashboard/refund-requests" do
    erb :refund_requests
end

get "/barista-dashboard/customer-search" do
    erb :barista_customer_search
end