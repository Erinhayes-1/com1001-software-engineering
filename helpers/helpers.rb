require_relative "validation"
# ... Add "require" statements for your own helpers here ...

# Register helpers with Sinatra
helpers do
  # This is so that we get to use the "h" method in views
  include ERB::Util

  # This is so that we include useful validation methods
  include Validation

  # Account helper methods for database
  def get_account_type(account)
    if account.is_a?(Customer)
      return "customer"
    elsif account.is_a?(Employee)
      return "employee"
    end
  end

  def secure_dashboard(dashboard)
    if !logged_in?
      puts "not logged in"
      redirect "/"
    end

    @user_type = session[:user_type].downcase

    case dashboard
    when "admin"
      if @user_type != "admin"
        redirect "/"
      end
    when "manager"
      if @user_type != "admin" && @user_type != "manager"
        redirect "/"
      end
    when "barista"
      if @user_type == "customer"
        redirect "/"
      end
    end

  end

  # Get account id for customer or employee
  def get_id(account)
    if account.is_a?(Customer)
      return account.CustomerID
    elsif account.is_a?(Employee)
      return account.EmployeeID
    end
  end

  def get_account_type_by_id(id)
    if Customer.where(CustomerID: id)
      return "customer"
    elsif Employee.where(EmployeeID: id)
      return "employee"
    end
  end

  def get_account(account_type, id)
    if account_type.downcase == "customer" && Customer.id_exists?(id)
      return Customer[id]
    elsif account_type.downcase == "employee" && Employee.id_exists?(id)
      return Employee[id]
    end
  end

  def logged_in?
    puts "logged in?"
    return !!session[:user_id]
  end

  # Auth helper
  def current_user
    @current_user ||= Customer.where(CustomerID: session[:customer_id]) if session[:customer_id]
  end

  def current_employee
    @current_employee ||= Employee.where(EmployeeID: session[:user_id]) if session
  end

  def log_out
    puts "logging out"
  end

  def get_user_type(email)
    @is_customer = (Customer.where(email: email).first != nil)
    @is_employee = (Employee.where(email: email).first != nil)

    if @is_employee
      "employee"
    elsif @is_customer
      "customer"
    else
      raise "User does not exist"
    end
  end

  def redirect_user(role)

    case role.downcase
    when "customer"
        redirect "/customer-dashboard"
    when "admin"
        redirect "/admin-dashboard/admin-open-accounts"
    when "manager"
        redirect "/manager-dashboard"
    when "barista"
        redirect "/barista-dashboard"
    else
        raise ArgumentError, "Invalid user role"
    end
  end
end 
