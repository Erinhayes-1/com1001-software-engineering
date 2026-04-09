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
        puts @customer.CustomerID
        puts @customer.AccountCreationDate
        puts @customer.LastLoginTime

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