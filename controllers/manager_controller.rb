get "/manager-dashboard" do
    erb :manager_dashboard
end

get "/manager-dashboard/manager-menu" do
    erb :manager_menu_view
end

get "/manager-dashboard/manager-stock-page" do
    erb :manager_stock_page
end

get "/manager-dashboard/manager-customer-search" do
    erb :manager_customer_search
end

get "/manager-dashboard/manager-account-details" do
    erb :manager_account_details
end

get "/manager-dashboard/manager-customer-search/manager-customer-loyalties" do
    erb :manager_customer_loyalties
end