get "/customer-dashboard/checkout" do

  if session[:customer_id].nil?
    redirect "/log-in"
  end

  customer_id = session[:customer_id]

  cart = DB[:Orders]
    .where(CustomerID: customer_id, OrderStatus: "Cart")
    .first

  if cart.nil?
    redirect "/customer-dashboard/cart"
  end

  erb :checkout
end

#payment proccesses
get "/customer-dashboard/payment-confirmation" do
  customer_id = session[:customer_id]

  cart = DB[:Orders]
    .where(CustomerID: customer_id, OrderStatus: "Cart")
    .first

  redirect "/customer-dashboard/cart" if cart.nil?

  cart_items = DB[:OrderItems]
    .join(:Items, ItemID: :ItemID)
    .where(OrderID: cart[:OrderID])
    .select(:Category, Sequel[:OrderItems][:Price], :Quantity)
    .all

  drink_count = cart_items
    .select { |item| item[:Category] == "Drink" }
    .sum { |item| item[:Quantity].to_i }

  loyalty = DB[:Loyalty]
    .where(CustomerID: customer_id)
    .first

  if loyalty.nil?
    DB[:Loyalty].insert(
      CustomerID: customer_id,
      Discount: 0,
      StampCount: 0
    )
    current_stamps = 0
  else
    current_stamps = loyalty[:StampCount].to_i
  end

  free_drink_discount = 0 

  if current_stamps >= 10
    cheapest_drink = cart_items
      .select { |item| item[:Category] == "Drink" }
      .min_by { |item| item[:Price].to_f }

    if cheapest_drink
      free_drink_discount = cheapest_drink[:Price].to_f
      current_stamps -= 10
    end
  end

  new_stamp_count = current_stamps + drink_count

  DB[:Loyalty]
    .where(CustomerID: customer_id)
    .update(
      StampCount: new_stamp_count,
      Discount: free_drink_discount
    )

  items_total = cart_items.sum do |item|
    item[:Price].to_f * item[:Quantity].to_i
  end

  shipping_fee = cart[:OrderType] == "Shipping" ? 3.99 : 0

  final_total = items_total + shipping_fee - free_drink_discount
  final_total = 0 if final_total < 0

  DB[:Orders]
    .where(OrderID: cart[:OrderID])
    .update(
      TotalCost: final_total,
      OrderStatus: "Completed"
    )


  @order = DB[:Orders].where(OrderID: cart[:OrderID]).first
  @free_drink_discount = free_drink_discount
  @stamps_earned = drink_count

  erb :payment_confirmation
end

get "/customer-dashboard/fullfilment" do
  erb :fullfilment_choice
end

post "/customer-dashboard/fullfilment/select" do
  customer_id = session[:customer_id]
  order_type = params[:order_type]

  shipping_fee = order_type == "Shipping" ? 3.99 : 0
  shipping_id = order_type == "Shipping" ? rand(100000..999999) : nil

  cart = DB[:Orders]
    .where(CustomerID: customer_id, OrderStatus: "Cart")
    .first

  DB[:Orders]
    .where(OrderID: cart[:OrderID])
    .update(
      OrderType: order_type,
      TrackingID: shipping_id,
      TotalCost: cart[:TotalCost].to_f + shipping_fee
    )

  redirect "/customer-dashboard/checkout"
end