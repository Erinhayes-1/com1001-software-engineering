# pages

get "/customer-dashboard" do
    erb :customer_dashboard
end

get "/customer-dashboard/in-store-item-menu" do
  customer_id = session[:customer_id]

  @items = DB[:Items]
    .where(Category: "Drink")
    .order(:ItemID)
    .all

  @favourite_item_ids = DB[:Favourites]
  .where(CustomerID: customer_id)
  .select_map(:ItemID)
  .map(&:to_i)

  erb :in_store_items_menu
end

get "/customer-dashboard/beans-menu" do
  customer_id = session[:customer_id]

  @items = DB[:Items]
    .where(Category: "Bean")
    .order(:ItemID)
    .all

  @favourite_item_ids = DB[:Favourites]
  .where(CustomerID: customer_id)
  .select_map(:ItemID)
  .map(&:to_i)

  erb :beans_menu
end

# cart functionality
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

# favourite item functionality
post "/customer-dashboard/favourites/toggle" do
redirect "/log-in" if session[:customer_id].nil?

  item_id = params[:item_id].to_i
  customer_id = session[:customer_id]

  favourite = DB[:Favourites]
    .where(CustomerID: customer_id, ItemID: item_id)
    .first

  if favourite.nil?
    DB[:Favourites].insert(
      CustomerID: customer_id,
      ItemID: item_id
    )
  else
    DB[:Favourites]
    .where(CustomerID: customer_id, ItemID: item_id)
    .delete
  end

  redirect params[:return_to]
end

# remove item from cart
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

# checkout page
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

get "/customer-dashboard/purchase-history" do
  
  if session[:customer_id].nil?
    redirect "/log-in"
  end

  customer_id = session[:customer_id]

  @orders = DB[:Orders]
    .where(CustomerID: customer_id)
    .exclude(OrderStatus: "Cart")
    .order(Sequel.desc(:OrderDate))
    .all

  @order_items = {}

  @orders.each do |order|
    @order_items[order[:OrderID]] = DB[:OrderItems]
      .join(:Items, ItemID: :ItemID)
      .where(OrderID: order[:OrderID])
      .select(
        :CoffeeType,
        :ItemDescription,
        :Quantity,
        Sequel[:OrderItems][:Price],
        :Milktype,
        :Size
      )
      .all
  end

  erb :purchase_history
end






