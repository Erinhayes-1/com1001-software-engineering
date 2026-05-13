get "/customer-sign-up" do
    puts "get sign up: "
    # puts session["logged_in"]
    # puts session[:user_id]

    if current_user
        @role = session[:user_type]
        redirect_user(@role)
    end

    erb :sign_up
end

post "/sign-up" do
    puts "post sign up: "
    # puts session["logged_in"]
    # puts session[:user_id]

    # Check if the user has an account already
    @customers = Customer.where(Email: params.fetch("email", ""))
    
    if @customers.empty?()
        # Create account
        @customer = Customer.new

        @customer.signup(params)
        @customer.save

        session[:logged_in] = true
        session[:user_id] = @customer.CustomerID
        session[:user_type] = "customer"

        # Redirect user to their dashboard
        redirect '/customer-dashboard'
    else 
        @error = "An account with that email already exists"
    end
end

get "/log-in" do
  if logged_in?
    puts "user type"
    puts session[:user_type]
    redirect_user(session[:user_type])
  end
  @account_type = "customer"
  erb :log_in
end

get "/employee-log-in" do
  @account_type = "employee"
  erb :log_in
end

post "/log-in" do

    begin 
        #Find user type of account
        @user_type = get_user_type(params.fetch("email", ""))

        if @user_type == "customer"

            @customer = Customer.where(Email: params.fetch("email", "")).first
            @customer.authenticate(params.fetch("password", ""))
            
            session.clear

            # Handle deleted/suspended accounts
            if @customer.AccountStatus == "deleted"
                raise "Your account has been deleted"
            elsif @customer.AccountStatus == "suspended"
                raise "Your account has been suspended"
            end

            session[:logged_in] = true
            session[:user_id] = @customer.CustomerID
            session[:user_type] = "customer"

            redirect "/customer-dashboard"
        elsif @user_type == "employee"

            puts "employee"
            @employee = Employee.where(Email: params.fetch("email", "")).first
            ## Authenticate employee -- Needs to be done

            session.clear

            session["logged_in"] = true
            session[:user_id] = @employee.EmployeeID

            @role = @employee.Role

            session[:user_type] = @role
            redirect_user(@role)
        else
            raise ArgumentError
        end
    rescue
        @error = "Invalid details, please try again"
    end
    
    erb :log_in
end

post "/log-out" do
    puts "logging out...."
    session.clear
    redirect '/'
end