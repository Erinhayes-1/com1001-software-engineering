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