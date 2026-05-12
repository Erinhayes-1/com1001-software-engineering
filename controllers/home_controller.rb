get "/" do
    if logged_in?
        puts "already logged in"
    end

    erb :all_user_landing_page
end
