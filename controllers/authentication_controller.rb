get "/sign-up" do

    if logged_in?
        redirect_user(session[:user_type])
    end

    erb :sign_up
end

post "/sign-up" do

    # Check if the user has an account already
    @customers = Customer.where(Email: params.fetch("email", ""))
    
    begin 
        if @customers.empty?()
            # Create account
            @customer = Customer.new

            if !@customer.signup(params)
                raise "Invalid email or password"
            end
            @customer.save

            @loyalty = Loyalty.new
            @loyalty_number = SecureRandom.random_number(10_000)
            
            @loyalty.load(
                "LoyaltyID" => @loyalty_number,
                "CustomerID" => @customer.CustomerID,
                "Discount" => 0,
                "StampCount" => 0
            )
            @loyalty.save

            session[:logged_in] = true
            session[:user_id] = @customer.CustomerID
            session[:user_type] = "customer"

            # Redirect user to their dashboard
            redirect '/customer-dashboard'
        else 
            raise "An account with that email already exists"
        end
    rescue => e
        @error = e.message
    end

    erb :sign_up
end

get "/log-in" do
  if logged_in?
    redirect_user(session[:user_type])
  end
  erb :log_in
end

post "/log-in" do

    begin 
        #Find user type of account
        @user_type = get_user_type(params.fetch("email", ""))

        if @user_type == "customer"
            @customer = Customer.where(Email: params.fetch("email", "")).first
            puts "Tests"
            auth = @customer.authenticate(params.fetch("password", ""))
            puts "AFTER: #{auth}"

            if auth
                puts "customer in"
            
                session.clear

                # Handle deleted/suspended accounts
                if @customer.AccountStatus == "deleted"
                    raise "Your account has been deleted"
                elsif @customer.AccountStatus == "suspended"
                    raise "Your account has been suspended"
                else 
                    session["logged_in"] = true
                    session[:user_id] = @customer.CustomerID
                    session[:user_type] = "customer"

                    redirect "/customer-dashboard"
                end
            else
                puts "auth returned false"
                raise "Wrong password, please try again"
            end
            
        elsif @user_type == "employee"

            @employee = Employee.where(Email: params.fetch("email", "")).first

            if @employee.authenticate(params.fetch("password", ""))
                puts "employee in"
                session.clear

                # Handle deleted/suspended accounts
                if @employee.AccountStatus == "deleted"
                    raise "Your account has been deleted"
                elsif @employee.AccountStatus == "suspended"
                    raise "Your account has been suspended"
                else 
                    session["logged_in"] = true
                    session[:user_id] = @employee.EmployeeID
                    
                    @role = @employee.Role

                    session[:user_type] = @role
                    redirect_user(@role)
                end
            else
                raise "Wrong password, please try again"
            end
        else
            raise "User does not exist"
        end
    rescue => e
        @error = e.message
    end
    
    erb :log_in
end

post "/log-out" do
    session.clear
    redirect '/'
end