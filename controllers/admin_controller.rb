get "/admin-dashboard" do
    erb :admin_dashboard
    #redirect instead of seperate pages?
end

get "/admin-open-accounts" do
    erb :admin_open_accounts
end

get "/admin-suspended-accounts" do
    erb :admin_suspended_accounts
end

get "/admin-deleted-accounts" do
    erb :admin_deleted_accounts
end

get "/user-detail-page" do
  erb :admin_user_details
end

# post "/filter-accounts" do
#     @test = params.fetch("test","")
#     puts @test
#     redirect "/admin-dashboard"
# end