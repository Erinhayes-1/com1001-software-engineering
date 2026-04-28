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
    erb :log_in
end

post "/log-in" do
    @customer = Customer.where(Email: params.fetch("email", "")).first

    @password_correct = @customer.encrypt_password(params.fetch("password", "").strip)


    if @customer
        session["logged_in"] = true
        redirect "/customer-dashboard"
    end
end