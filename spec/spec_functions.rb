def spec_before
  # Implementation goes here - if needed - providing, for example,
  # blank default database to prevent testing errors resulting
  # from an incorrect starting state.
  Customer.dataset.delete
end

def add_test_customer_to_db()
  customer = Customer.new
end