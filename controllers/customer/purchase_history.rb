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