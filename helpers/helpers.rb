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
    if account_type == "customer" && Customer.id_exists?(id)
      return Customer[id]
    elsif account_type == "employee" && Employee.id_exists?(id)
      return Employee[id]
    end
  end

  def logged_in?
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
    end
  end

  def redirect_user(role)
    puts role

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
        puts "Invalid user role"
        raise ArgumentError, "Invalid user role"
    end
  end
end 
