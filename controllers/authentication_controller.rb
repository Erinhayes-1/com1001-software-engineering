get "/sign-up" do
    puts current_user
    puts session

    if current_user
        redirect "/customer-dashboard"
    else
        puts "no current user"
    end

    erb :sign_up
end

post "/sign-up" do

    # Check if the user has an account already
    @customers = Customer.where(Email: params.fetch("email", ""))
    
    if @customers.empty?()
        # Create account
        @customer = Customer.new

        @customer.signup(params)
        @customer.save


        # Redirect user to their dashboard
        redirect '/customer-dashboard'
    else 
        @error = "An account with that email already exists"
    end
end

get "/log-in" do
    if session
        puts session
    end


    erb :log_in
end

post "/log-in" do
    @customer = Customer.where(Email: params.fetch("email", "")).first
    puts @customer

    if @customer && @customer.authenticate(params.fetch("password", ""))
        puts @customer.CustomerID
        session["logged_in"] = true
        session[:customer_id] = @customer.CustomerID
        redirect "/customer-dashboard"
    else
        puts "auth error"
    end
end