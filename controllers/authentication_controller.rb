get "/sign-up" do
    if current_user
        redirect "/customer-dashboard"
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
    erb :log_in
end

post "/log-in" do

    #Find user type of account
    @user_type = get_user_type(params.fetch("email", ""))

    puts params.fetch("email", "")

    if @user_type == "customer"

        begin 
            @customer = Customer.where(Email: params.fetch("email", "")).first
            @customer.authenticate(params.fetch("password", ""))
            
            # Handle deleted/suspended accounts
            if @customer.AccountStatus == "deleted"
                raise "Your account has been deleted"
            elsif @customer.AccountStatus == "suspended"
                raise "Your account has been suspended"
            end

            session["logged_in"] = true
            session[:customer_id] = @customer.CustomerID

            puts "redirecting user"
            redirect "/customer-dashboard"
        rescue
            @error = "Invalid email or password"
            puts @error
        end
    elsif @user_type == "employee"

        begin 
            @employee = Employee.where(Email: params.fetch("email", "")).first
            ## Authenticate employee

            puts @employee
            @role = @employee.Role

            puts @role

            case @role
            when "Admin"
                redirect "/admin-dashboard/admin-open-accounts"
            when "Manager"
                redirect "/manager-dashboard"
            when "Barista"
                redirect "/barista-dashboard"
            else
                puts "Error, role is not correct"
            end

        rescue => e
            puts e.message
        end
    end

end

post "/log-out" do
    session.clear
    redirect '/'
end