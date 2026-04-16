def spec_before
end

def add_test_customer_to_db()
  customer = Customer.new
end

def empty_database()
  OrderItem.dataset.delete
  Payment.dataset.delete
  Refund.dataset.delete
  Stock.dataset.delete

  Order.dataset.delete
  Item.dataset.delete
  Employee.dataset.delete
  Customer.dataset.delete
end