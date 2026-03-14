get "/admin-dashboard" do
    @customers = Customer.all
    puts @customers
    erb :"admin/admin_dashboard"
    #redirect instead of seperate pages?
end

get "admin/admin-open-accounts" do
    session[:selected_tab] = "open_accounts"
    redirect "/admin-dashboard"
end

get "/admin-suspended-accounts" do
    session[:selected_tab] = "suspended_accounts"
    redirect "/admin-dashboard"
end

get "/admin-deleted-accounts" do
    session[:selected_tab] = "deleted_accounts"
    redirect "/admin-dashboard"
end

get "/admin-user-detail-page" do
  erb :"admin/admin_user_details"
end

get "/admin-log-details" do
  erb :"admin/admin_log_details"
end

get "/create-employee-account" do
  erb :"admin/admin_create_employee_account"
end

get "/admin-orders" do
  erb :"admin/admin_view_orders"
end


# get "/filter-accounts" do
#     @test = params.fetch("test","")
#     puts @test
#     redirect "/admin-dashboard"
# end

# get "sort-accounts" do
# end