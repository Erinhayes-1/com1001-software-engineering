post "/customer-dashboard/cart/add" do
  item_id = params[:item_id].to_i #take out item id from the post, convert to int
  customer_id = session[:customer_id]
  milk_type = params[:milk_type]
  size = params[:size]

  # Check if anything is currently in cart:
  cart = DB[:Orders]
    .where(CustomerID: customer_id, OrderStatus: "Cart")
    .first

  # If cart is empty, make a row
  if cart.nil?
    cart_id = DB[:Orders].insert(
      CustomerID: customer_id,
      OrderDate: Time.now,
      TotalCost: 0,
      OrderStatus: "Cart",
      OrderType: "Instore"
    )
  else
    cart_id = cart[:OrderID]
  end

  # Find the item selected
  item = DB[:Items].where(ItemID: item_id).first

  # define exisiting cart
  existing_cart_item = DB[:OrderItems]
    .where(
      OrderID: cart_id, 
      ItemID: item_id,
      MilkType: milk_type,
      Size: size
    )
    .first

  # Add items to cart
  if existing_cart_item.nil?
    DB[:OrderItems].insert(
      OrderID: cart_id,
      ItemID: item_id,
      Quantity: 1,
      Price: item[:Price],
      MilkType: milk_type,
      Size: size
    )
  else
    DB[:OrderItems]
    .where(
      OrderID: cart_id, 
      ItemID: item_id,
      MilkType: milk_type,
      Size: size
    )
    .update(
      Quantity: existing_cart_item[:Quantity] + 1
    )
    
  end

  redirect params[:return_to]
    
end

get "/customer-dashboard/cart" do
  customer_id = session[:customer_id]

  cart = DB[:Orders]
    .where(CustomerID: customer_id, OrderStatus: "Cart")
    .first

  if cart.nil?
    @cart_items = []
    @total_cost = 0
  else
    @cart_items = DB[:OrderItems]
      .join(:Items, ItemID: :ItemID)
      .where(OrderID: cart[:OrderID])
      .select(
        Sequel[:OrderItems][:ItemID],
        :CoffeeType,
        :ItemDescription,
        Sequel[:OrderItems][:Price],
        :Quantity,
        :MilkType,
        :Size
      )
      .all

    @total_cost = @cart_items.sum do |item|
      item[:Price].to_f * item[:Quantity].to_i
    end
  end

  erb :shopping_cart
  
end

post "/customer-dashboard/cart/remove" do

  puts "route hit"

  item_id = params[:item_id].to_i
  customer_id = session[:customer_id]

  cart = DB[:Orders]
    .where(CustomerID: customer_id, OrderStatus: "Cart")
    .first

   unless cart.nil?
    DB[:OrderItems]
      .where(
        Sequel[:OrderItems][:OrderID] => cart[:OrderID],
        Sequel[:OrderItems][:ItemID] => item_id
        )
      .delete
   end
   
   redirect "/customer-dashboard/cart"
end