post "/customer-dashboard/favourites/toggle" do
  require_customer_login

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