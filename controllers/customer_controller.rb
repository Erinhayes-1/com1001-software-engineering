# pages

get "/customer-dashboard" do
    erb :customer_dashboard
end

get "/customer-dashboard/in-store-item-menu" do
  erb :in_store_items_menu
end

get "/customer-dashboard/beans-menu" do
  erb :beans_menu
end

# cart functionality
post "/customer-dashboard/cart/add" do
  item_id = params[:item_id].to_i #take out item id from the post, convert to int
  customer_id = 1 #temp until log in is set up

  puts "customer #{customer_id} added item: #{item_id} to cart"

  redirect "/customer-dashboard/in-store-item-menu"
end
