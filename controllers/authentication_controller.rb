get "/customer-sign-up" do
    puts "get sign up: "
    # puts session["logged_in"]
    # puts session[:user_id]

    @account_type = "customer"
    if current_user
        redirect "/customer-dashboard"
    end

    erb :sign_up
end

get "/employee-sign-up" do
    # puts session[:user_id]

    # session[:customer_id] = customer.CustomerID
    @account_type = "employee"
    if current_user
        redirect "/customer-dashboard"
    end

    erb :sign_up
end

post "/sign-up" do
    puts "post sign up: "
    # puts session["logged_in"]
    # puts session[:user_id]
    @user_type = params.fetch("account_type", "")

    # Check if the user has an account already
    if @user_type == "customer"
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
    else
      
end

get "/customer-log-in" do
  @account_type = "customer"
  erb :log_in
end

get "/employee-log-in" do
  @account_type = "employee"
  erb :log_in
end

post "/log-in" do

    #Find user type of account
    @user_type = params.fetch("account_type", "")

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

            session[:logged_in] = true
            session[:user_id] = @customer.CustomerID
            session[:user_type] = "customer"

            redirect "/customer-dashboard"
        rescue
            @error = "Invalid email or password"
        end
    redirect "/customer-log-in"
    elsif @user_type == "employee"

        puts "employee"
        begin 
            @employee = Employee.where(Email: params.fetch("email", "")).first
            ## Authenticate employee -- Needs to be done

            session["logged_in"] = true
            session[:user_id] = @employee.EmployeeID  
            @role = @employee.Role

            case @role
            when "Admin"
                session[:user_type] = "admin"
                redirect "/admin-dashboard"
            when "Manager"
                session[:user_type] = "manager"
                redirect "/manager-dashboard"
            when "Barista"
                session[:user_type] = "barista"
                redirect "/barista-dashboard"
            else
                puts "Error, role is not correct"
            end

        rescue => e
            @error = "Invalid details, please try again"
        end
      redirect "/employee-log-in"
    end
  end

post "/log-out" do
    puts "logging out...."
    session.clear
    redirect '/'
end