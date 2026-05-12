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


#THESE ARE HERE TO SHOW STAMP COUNT WORKS IN SCRUM MEETING DELETE AFTER IF I FORGOT - Matthew :)
get "/fake-customer-login" do
    session[:customer_id] = 1
    redirect "/"
end

get "/fake-logout" do
    session.clear
    redirect "/"
end