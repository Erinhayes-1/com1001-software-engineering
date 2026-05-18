require "bcrypt"

def spec_before
  empty_database
end


#empty database before each test
def empty_database()
  OrderItem.dataset.delete
  DB[:Favourites].delete
  HelpTicket.dataset.delete
  Refund.dataset.delete
  Payment.dataset.delete
  Stock.dataset.delete
  Loyalty.dataset.delete
  Order.dataset.delete
  Item.dataset.delete
  Employee.dataset.delete
  Customer.dataset.delete
end

# Logs in as a customer if any issues occur
def login(account_type: "customer")

  # Create new account
  case account_type.downcase
  when "admin"
    account = add_test_employee_to_db(role: "Admin", password: "pass", name: "admin1", email: "email")
  when "barista"
    account = add_test_employee_to_db(role: "Barista", password: "pass", email: "email")
  when "manager"
    account = add_test_employee_to_db(role: "Manager", password: "pass", email: "email")
  when "customer"
    account = add_test_customer_to_db(email: "email", password: "pass")
  else
    account = add_test_customer_to_db(email: "email", password: "pass")
  end

  # Log in
  visit "/log-in"
  fill_in("email", with: account.Email)
  fill_in("password", with: "pass")
  click_button "Log in"

  return account
end

#FOR MODELS
def add_test_customer_to_db(
  id: nil,
  name: "Test",
  email: "test@test.com",
  password: "password",
  status: "open",
  creation_date: Date.current,
  last_login: Date.current
)

  #create an empty customer object
  customer = Customer.new
  customer.CustomerID = id if id
  customer.Name = name
  customer.Email = email
  customer.Password = Customer.encrypt_password(password)
  customer.AccountStatus = status
  customer.AccountCreationDate = creation_date
  customer.LastLoginTime = last_login

  #add it to test db
  customer.save_changes
  #return 
  customer
end

def add_test_employee_to_db(
  employee_id: nil,
  name: "Test",
  email: "test@test.com",
  password: "password",
  status: "open",
  role: "Admin",
  creation_date: Date.current,
  last_login: Date.current
)

  #create an empty employee object
  employee = Employee.new
  employee.EmployeeID = employee_id if employee_id
  employee.Name = name
  employee.Email = email
  employee.Password = Employee.encrypt_password(password)
  employee.AccountStatus = status
  employee.Role = role
  employee.AccountCreationDate = creation_date
  employee.LastLoginTime = last_login
 
  employee.save_changes

  employee
end

def add_test_loyalty_to_db(
  loyalty_id: nil,
  customer_id: ,
  discount: 0.00,
  stamp_count: 0
)

  #create an empty loyalty object
  loyalty = Loyalty.new
  loyalty.LoyaltyID = loyalty_id if loyalty_id
  loyalty.CustomerID = customer_id
  loyalty.Discount = discount
  loyalty.StampCount = stamp_count
  
  loyalty.save_changes

  loyalty
end

def add_test_item_to_db(
  item_id: nil,
  item_description: "Test Coffee",
  price: 3.5,
  coffee_type: "Latte",
  bean_type: "House Blend",
  roastlvl: "Medium",
  origin: "Brazil",
  category: "Drink"
)

  #create an empty item object
  item = Item.new
  item.ItemID = item_id if item_id
  item.ItemDescription = item_description
  item.Price = price
  item.CoffeeType = coffee_type
  item.BeanType = bean_type
  item.Roastlvl = roastlvl
  item.Origin = origin
  item.Category = category

  item.save_changes
  
  item
end

def add_test_order_to_db(
  order_id: ,
  customer_id: ,
  order_date: DateTime.now,
  total_cost: 8.0,
  order_status: "Pending",
  order_type: "Online",
  tracking_id: 1,
  discount_applied: false
)

  #create an empty order object
  order = Order.new
  order.CustomerID = customer_id
  order.OrderID = order_id 
  order.OrderDate = order_date
  order.TotalCost = total_cost
  order.OrderStatus = order_status
  order.OrderType = order_type
  order.TrackingID = tracking_id
  order.DiscountApplied = discount_applied

  order.save_changes
 
  order
end

def add_test_refund_to_db(
  refund_id: nil,
  order_id:,
  customer_id:,
  refund_amount: 8.0,
  reason: "Reason",
  refund_status: "Pending",
  refund_date: "2026-04-24",
  tracking_id: 1
)

  #create an empty refund object
  refund = Refund.new
  refund.RefundID = refund_id if refund_id
  refund.OrderID = order_id
  refund.CustomerID = customer_id
  refund.RefundAmount = refund_amount
  refund.Reason = reason
  refund.RefundStatus = refund_status
  refund.RefundDate = refund_date
  refund.ExternalTrackID = tracking_id
  #add to test db
  refund.save_changes

  refund
end

def add_test_stock_to_db(
  stock_id: nil,
  item_id: ,
  stock_num: 0,
  low_threshold: 0
)

  #create an empty stock object
  stock = Stock.new
  stock.StockID = stock_id if stock_id
  stock.ItemID = item_id
  stock.StockNum = stock_num
  stock.LowThreshold = low_threshold
  #add to test db
  stock.save_changes

  stock
end


def add_test_payment_to_db(
  payment_id: nil,
  order_id:,
  store_order_numb: "ONL-500",
  shipping_id: 7001,
  payment_status: "Paid",
  payment_method: "Card"
)

  #create an empty payment object
  payment = Payment.new
  payment.PaymentID = payment_id if payment_id
  payment.OrderID = order_id
  payment.StoreOrderNumb = store_order_numb
  payment.PaymentStatus = payment_status
  payment.ShippingID = shipping_id
  payment.PaymentMethod = payment_method
  #add to test db
  payment.save_changes
  #return
  payment
end

def add_test_order_item_to_db(
  quantity: 1,
  price: 10.0,
  order_id: 1,
  item_id: 1
)
  #create an empty item object
  order_item = OrderItem.new
  order_item.OrderID = order_id
  order_item.ItemID = item_id
  order_item.Quantity = quantity
  order_item.Price = price
  #add to test db
  order_item.save_changes
  #return
  order_item
end

def add_test_ticket_to_db(
  customer_id: ,
  related_order_id: nil,
  query: "query",
  issue_type: "Account Issue",
  assigned_queue: "Admin",
  ticket_status: "Open"
  )
  #create an empty ticket object
  help_ticket = HelpTicket.new
  help_ticket.CustomerID = customer_id
  help_ticket.QueryText = query
  help_ticket.IssueType = issue_type
  help_ticket.AssignedQueue = assigned_queue
  help_ticket.RelatedOrderID = related_order_id if !related_order_id.nil?
  help_ticket.TicketStatus = ticket_status
  help_ticket.CreatedAt = Time.now
  #add to test db
  help_ticket.save_changes
  #return
  help_ticket
end

#FOR ACCEPTANCE
#refund requests test data
def refunds_acceptance_tests
  #create a customer
  customer = add_test_customer_to_db
  
  #create an order with a known date to work out if refund is expired
  order = add_test_order_to_db(customer_id: customer.CustomerID, order_id: 500, 
    order_date: "2026-03-01")

  Payment.create(
    PaymentID: 1,
    OrderID: order.OrderID,
    StoreOrderNumb: nil,
    ShippingID: nil,
    PaymentStatus: "Paid",
    PaymentMethod: "Card"
  )

  #create refunds 1 2 and 3 to use in different acceptanc tests
  Refund.create(
    RefundID: 1,
    OrderID: order.OrderID,
    CustomerID: customer.CustomerID,
    RefundAmount: 5.0,
    Reason: "Normal 1",
    RefundStatus: "Pending",
    RefundDate: "2026-03-06"
  )

  Refund.create(
    RefundID: 2,
    OrderID: order.OrderID,
    CustomerID: customer.CustomerID,
    RefundAmount: 8.0,
    Reason: "Normal 2",
    RefundStatus: "Approved",
    RefundDate: "2026-03-06"
  )

  Refund.create(
    RefundID: 3,
    OrderID: order.OrderID,
    CustomerID: customer.CustomerID,
    RefundAmount: 7.0,
    Reason: "Expired",
    RefundStatus: "Pending",
    RefundDate: "2026-03-25"
  )
  return customer
end

#outgoing orders test data
def orders_acceptance_tests
  customer = add_test_customer_to_db

  #create OrderID 1 for tests
  order1 = Order.create(
    OrderID: 1,
    CustomerID: customer.CustomerID,
    OrderType: "Online",
    OrderStatus: "To Fulfil",
    OrderDate: "2026-03-01",
    TrackingID: nil
  )

  order2 = Order.create(
   OrderID: 2,
   CustomerID: customer.CustomerID,
   OrderType: "Online",
   OrderStatus: "Shipped",
   OrderDate: "2026-03-01",
   TrackingID: "ON12345678UK"
  )
  #create a payment for OrderID 1
  payment = Payment.create(
    PaymentID: 1,
    OrderID: 1,
    PaymentStatus: "Paid"
  )

end

def search_acceptance_tests 
  
  #for normal increment (+1 stamp)
  a = add_test_customer_to_db(id: 1, name: "Alice", email: "a@test.com")
  Loyalty.create(
    LoyaltyID: 12345678,
    CustomerID: a.CustomerID,
    StampCount: 3,
    Discount: 0.0
  )

  #for when 10 stamps is reached and 5.0 is added to balance
  b = add_test_customer_to_db(id: 2, name: "Bob", email: "b@test.com")
  Loyalty.create(
    LoyaltyID: 19876543,
    CustomerID: b.CustomerID,
    StampCount: 9,
    Discount: 0.0
  )

  #customer has no loyalty account
  c = add_test_customer_to_db(id: 3, name: "Carly", email: "c@test.com")

  { alice: a, bob: b, carly: c}
end

def dashboard_acceptance_tests

  #create customer and items
  customer1 = add_test_customer_to_db(id: 1, name: "one", email: "customer1@email.com")
  customer2 = add_test_customer_to_db(id: 2, name: "two", email: "customer2@email.com")

  item1 = add_test_item_to_db(item_id: 1, coffee_type: "Latte", price: 3.50)
  item2 = add_test_item_to_db(item_id: 2, coffee_type: "Americano", price: 2.50)
  item3 = add_test_item_to_db(item_id: 3, coffee_type: "Whole Bean", category: "Bean")
  item4 = add_test_item_to_db(item_id: 4, coffee_type: "Whole Bean", category: "Bean")

  #create in store orders for today
  order1 = add_test_order_to_db(
    order_id: 100,
    customer_id: customer1.CustomerID,
    total_cost: 7.00,
    order_type: "In-Store",
    order_status: "Completed",
    tracking_id: nil
  )

  order2 = add_test_order_to_db(
    order_id: 101,
    customer_id: customer2.CustomerID,
    total_cost: 2.50,
    order_type: "In-Store",
    order_status: "Completed",
    tracking_id: nil,
    discount_applied: true
  )

  #add order items
  add_test_order_item_to_db(order_id: 100, item_id: 1, quantity: 2, price: 3.50)
  add_test_order_item_to_db(order_id: 101, item_id: 2, quantity: 1, price: 2.50)

  #add payments
  add_test_payment_to_db(payment_id: 200, order_id: 100, payment_method: "Card", store_order_numb: "IST-100")
  add_test_payment_to_db(payment_id: 201, order_id: 101, payment_method: "Cash", store_order_numb: "IST-101")

  #create a refund request
  refund = add_test_refund_to_db(order_id: 100, customer_id: customer1.CustomerID)

  #create an outgoing order
  outgoing = add_test_order_to_db(
    order_id: 200,
    customer_id: customer1.CustomerID,
    order_type: "Online",
    order_status: "To Fulfil",
    tracking_id: 5000
  )

  stock1 = add_test_stock_to_db(stock_id: 1, item_id: 3, stock_num: 100, low_threshold: 10)
  stock2 = add_test_stock_to_db(stock_id: 2, item_id: 4, stock_num: 10, low_threshold: 25)
end

def login_as_customer(customer)
  visit "/log-in"

  fill_in "email", with: customer.Email
  fill_in "password", with: "password"
  click_button "Log in"
end

def stock_acceptance_tests
  item1 = add_test_item_to_db(item_id: 10, item_description: "Latte Beans")
  item2 = add_test_item_to_db(item_id: 11, item_description: "Espresso Roast")
  item3 = add_test_item_to_db(item_id: 12, item_description: "Decaf Beans")

  add_test_stock_to_db(item_id: 10, stock_num: 50, low_threshold: 10)
  add_test_stock_to_db(item_id: 11, stock_num: 5, low_threshold: 15)
  add_test_stock_to_db(item_id: 12, stock_num: 0, low_threshold: 5)
end

def menu_acceptance_tests
  add_test_item_to_db(item_id: 20, item_description: "Flat White", category: "Drink", price: 3.20)
  add_test_item_to_db(item_id: 21, item_description: "Ethiopian Beans", category: "Bean", price: 12.00)
end