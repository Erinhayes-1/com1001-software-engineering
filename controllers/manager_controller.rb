get "/manager-dashboard" do

    # Uncomment the line below to secure manager dashboard
    # secure_dashboard("manager")
    @instore_orders = Order.where(OrderType: 'In-Store').all
    @outgoing_orders = Order.where(OrderType: 'Online', OrderStatus: "To Fulfil").all
    @refund_requests = Refund.where(RefundStatus: 'Pending').all
    @total_customers = Customer.count
    @total_free_coffees = Order.where(DiscountApplied: true).count
    @processed_refunds = Refund.where(RefundStatus: 'Processed').count
    @top_products = OrderItem.join(:Items, ItemID: :ItemID)
                             .group_and_count(:ItemDescription)
                             .order(Sequel.desc(:count))
                             .limit(5).all

    erb :manager_dashboard
end

get "/manager-dashboard/manager-menu" do
    @item_search = params.fetch("item_search", "").strip

    @Items = if @item_search.empty?
                Item.all
             else
                Item.where(Sequel.ilike(:ItemDescription, "%#{@item_search}%"))
             end

    erb :manager_menu_view
end

get "/manager-dashboard/manager-stock-page" do
  @filter = params.fetch("filter_option", "")
  
  # Base query with eager loading to allow s.item.ItemDescription to work
  query = Stock.eager(:item)

  @stocks = case @filter
            when "stock_desc"
              query.order(Sequel.desc(:StockNum)).all
            when "stock_asc"
              query.order(:StockNum).all
            when "customer_bags"
              # Filtering based on your item naming convention in the DB
              query.join(:Items, ItemID: :ItemID).where(Sequel.like(:ItemDescription, '%250g%')).all
            when "barista_bags"
              query.join(:Items, ItemID: :ItemID).exclude(Sequel.like(:ItemDescription, '%250g%')).all
            when "popularity"
              query.join(:Items, ItemID: :ItemID)
                   .left_join(:OrderItems, ItemID: :Items__ItemID)
                   .group(:StockID)
                   .order(Sequel.desc(Sequel.function(:sum, :Quantity)))
                   .all
            else
              query.all
            end

  erb :manager_stock_page
end

get "/manager-dashboard/manager-customer-search" do
    @customer_search = params.fetch("customer_search", "").strip

    @filter = params.fetch("filter_option", "")

    query = Customer.left_join(:Loyalty, CustomerID: :CustomerID)

    unless @customer_search.empty?
    query = query.where(Sequel.ilike(:Name, "%#{@customer_search}%") | Sequel.ilike(:Email, "%#{@customer_search}%"))
  end

  @Customers = case @filter
               when "discount_desc" then query.order(Sequel.desc(:Discount)).all
               when "discount_asc"  then query.order(:Discount).all
               else query.order(:Name).all
               end
    erb :manager_customer_search
end

get "/manager-dashboard/manager-account-details" do


  @manager = get_account("employee",session[:user_id])


  

  erb :manager_account_details
end

get "/manager-dashboard/manager-customer-search/manager-customer-loyalties" do
    erb :manager_customer_loyalties
end

get "/edit" do
    item_id = params[:id].to_i
    @Item = Item.where(ItemID: item_id).first

    erb :manager_edit_item_view

end

post "/edit" do
    @Item = Item.where(ItemID: params[:ItemID]).first
    @Item.update(
        ItemDescription: params[:ItemDescription],
        Price: params[:Price],
        CoffeeType: params[:CoffeeType],
        BeanType: params[:BeanType],
        Roastlvl: params[:Roastlvl],
        Origin: params[:Origin],
        Category: params[:Category]
    )

    redirect "/manager-dashboard/manager-menu"

end

get "/add" do
    @Item = Item.new
    erb :manager_add_item_view
end

post "/add" do
    @Item = Item.new(
        ItemDescription: params[:ItemDescription],
        Price: params[:Price],
        CoffeeType: params[:CoffeeType],
        BeanType: params[:BeanType],
        Roastlvl: params[:Roastlvl],
        Origin: params[:Origin],
        Category: params[:Category]
    )

    if @Item.save
        redirect "/manager-dashboard/manager-menu"
    else
        erb :manager_add_item_view
    end
end

post "/update-threshold" do
  # Using your schema's StockID and LowThreshold
  Stock.where(StockID: params[:StockID]).update(
    LowThreshold: params[:LowThreshold].to_i
  )
  redirect "/manager-dashboard/manager-stock-page"
end

post "/update-customer-discount" do
  cust_id = params[:CustomerID]
  new_discount = params[:Discount].to_f

  # Check if a loyalty record exists; if not, create one. If yes, update it.
  loyalty = Loyalty.where(CustomerID: cust_id).first
  
  if loyalty
    loyalty.update(Discount: new_discount)
  else
    Loyalty.create(CustomerID: cust_id, Discount: new_discount, StampCount: 0)
  end

  redirect "/manager-dashboard/manager-customer-search"
end
