get "/sign-up" do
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
    puts session[:username]
    erb :log_in
end

post "/log-in" do
    @customer = Customer.where(Email: params.fetch("email", "")).first
    puts @customer

    if @customer && @customer.authenticate(params.fetch("password", ""))
        puts "successfully logged in"
        session["logged_in"] = true
        redirect "/customer-dashboard"
    else
        puts "auth error"
    end
end