get "/" do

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

    erb :all_user_landing_page
end
