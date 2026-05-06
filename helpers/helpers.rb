require_relative "validation"
# ... Add "require" statements for your own helpers here ...

# Register helpers with Sinatra
helpers do
  # This is so that we get to use the "h" method in views
  include ERB::Util

  # This is so that we include useful validation methods
  include Validation

  # ... Add your own helper modules here ...

  # Account helper methods for database
  def get_account_type(account)
    if account.is_a?(Customer)
      return "customer"
    elsif account.is_a?(Employee)
      return "employee"
    end
  end

  def get_id(account)
    if account.is_a?(Customer)
      return account.CustomerID
    elsif account.is_a?(Employee)
      return account.EmployeeID
    end
  end

  def get_account(account_type, id)
    if account_type == "customer" && Customer.id_exists?(id)
      return Customer[id]
    elsif account_type == "employee" && Employee.id_exists?(id)
      return Employee[id]
    end
  end

  # Auth helper
  def current_user
    @current_user ||= Customer.where(CustomerID: session[:customer_id]) if session[:customer_id]
  end

  def log_out
    puts "logging out"
  end

  def redirect_user


    # puts session[:customer_id]

    # @customer = Customer.first(email: email)

    # puts @customer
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
end 
