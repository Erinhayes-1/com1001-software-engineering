def spec_before
  empty_database
end

def empty_database()
  DB[:Accessibility].delete
  DB[:Loyalty].delete
  OrderItem.dataset.delete
  Refund.dataset.delete
  Payment.dataset.delete
  Order.dataset.delete
  DB[:Stocks].delete
  Item.dataset.delete
  Employee.dataset.delete
  Customer.dataset.delete
end

def add_test_customer_to_db(
  name: "Test",
  email: "test@test.com",
  password: "password",
  status: "Active"
)

  #create an empty customer object
  customer = Customer.new
  customer.Name = name
  customer.Email = email
  customer.Password = password
  customer.AccountStatus = status
  #add it to test db
  customer.save_changes
  #return 
  customer
end

def add_test_order_to_db(
  customer_id: ,
  order_id: ,
  order_date: "2026-04-01",
  total_cost: 8.0,
  order_status: "Pending",
  order_type: "Online"
)

  #create an empty order object
  order = Order.new
  order.CustomerID = customer_id
  order.OrderID = order_id 
  order.OrderDate = order_date
  order.TotalCost = total_cost
  order.OrderStatus = order_status
  order.OrderType = order_type
  #add it to test db
  order.save_changes
  #return
  order
end

def add_test_refund_to_db(
  order_id: ,
  customer_id: ,
  refund_amount: 8.0,
  reason: "Reason",
  refund_status: "Pending",
  refund_date: "2026-04-24"
)

  #create an empty refund object
  refund = Refund.new
  refund.OrderID = order_id
  refund.CustomerID = customer_id
  refund.RefundAmount = refund_amount
  refund.Reason = reason
  refund.RefundStatus = refund_status
  refund.RefundDate = refund_date
  #add to test db
  refund.save_changes
  #return
  refund
end

def add_test_item_to_db(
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
  item.ItemDescription = item_description
  item.Price = price
  item.CoffeeType = coffee_type
  item.BeanType = bean_type
  item.Roastlvl = roastlvl
  item.Origin = origin
  item.Category = category
  #add to test db
  item.save_changes
  #return
  item
end

