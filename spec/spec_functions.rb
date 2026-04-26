def spec_before
  empty_database
end

def add_test_customer_to_db()
  customer = Customer.new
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