get "/manager-dashboard" do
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
    search_term = params[:customer_text_field]
    all_customers = [
        {id: 1, name:"Karin Haddon"},
        {id: 2, name: "Matthew Dobson"},
        {id: 3, name: "Erin Hayes"},
        {id: 4, name: "Mohan Roda"},
        {id: 5, name: "Edward Kinge"},
        {id: 6, name: "Guy Allison"}
    ]

    if search_term.nil? || search_term.empty?
        @customers = all_customers
    else
        @customers = all_customers.select do |customer|
         customer[:name].downcase.include?(search_term.downcase)
        end
    end


    @search_term = search_term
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
