get "/manager-dashboard" do

    # Uncomment the line below to secure manager dashboard
    # secure_dashboard("manager")

    @instore_orders = []
    @instore_orders = Order.all.select {|o| o.OrderType == 'In-Store'}
    @outgoing_orders = Order.all.select { |o| o.OrderType == 'Online' && o.OrderStatus == "To Fulfil" }
    @refund_requests = Refund.all.select { |r| r.RefundStatus == 'Pending'}
    @total_free_coffees = @instore_orders.count { |o| o.DiscountApplied == true}
    @stocks = Stock.all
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
    @stocks = Stock.all


    erb :manager_stock_page
end

get "/manager-dashboard/manager-customer-search" do
    @customer_search = params.fetch("customer_search", "").strip

    @Customers = if @customer_search.empty?
                    Customer.all
                 else
                    Customer.where(Sequel.ilike(:Name, "%#{@customer_search}%"))
                 end
    erb :manager_customer_search
end

get "/manager-dashboard/manager-account-details" do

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
