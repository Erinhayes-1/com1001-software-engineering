#ALL ROUTES - CUSTOMER SEARCH
# Helper method
def handle_customer_search(search_term)
    @search_term = search_term

    #fetch data from db
    #use join to get most recent order date for each customer
    query = Customer.left_join(:Loyalty, CustomerID: :CustomerID)
                    .left_join(:Orders, CustomerID: :CustomerID)
                    .select_all(:Customers)
                    .select_append(
                        Sequel[:Loyalty][:StampCount],
                        Sequel[:Loyalty][:LoyaltyID],
                        Sequel[:Loyalty][:Discount],
                        Sequel.function(:max, Sequel[:Orders][:OrderDate]).as(:last_order)
                        )
                    .group(Sequel[:Customers][:CustomerID],
                           Sequel[:Loyalty][:LoyaltyID],
                           Sequel[:Loyalty][:StampCount],
                           Sequel[:Loyalty][:Discount])

    #handle add stamp logic
     if params[:add_stamp_trigger] == "true" && params[:customer_id]
        add_stamp(params[:customer_id].to_i)
     end
                  
    @customers = if @search_term.nil? || @search_term.strip.empty?
                    #show all if no search
                    query.all
                else
                    #search by name or loyalty number
                    query.where(Sequel.ilike(Sequel[:Customers][:Name], "%#{@search_term}%"))
                         .or(Sequel.ilike(Sequel[:Loyalty][:LoyaltyID].cast(String), "%#{@search_term}%"))
                         .all
                end
    #normalise search term
    if @customers.any? && search_term && !search_term.strip.empty?
        match = @customers.find { |c| c[:Name] && c[:Name].downcase.include?(@search_term.downcase)}
        @search_term = match[:Name] if match
    end
    erb :"barista/barista_customer_search"
end

def add_stamp(customer_id)
    loyalty = Loyalty[customer_id]

    #handling if there is no loyalty for a customer, 
    return if loyalty.nil? 
       
    #add one stamp 
    new_stamp_count = loyalty.StampCount.to_i + 1
    #if 10 stamps reached, reset and add 5.00 to balance
    if new_stamp_count >= 10
        loyalty.update(
            StampCount: 0,
            Discount: loyalty.Discount.to_f + 5.0
        )
    else
        loyalty.update(
            StampCount: new_stamp_count
        )
    end
end


get "/barista-dashboard/customer-search" do
    handle_customer_search(params[:customer_text_field])
end

get "/refund-requests/customer-search" do
    handle_customer_search(params[:customer_text_field])
end

get "/outgoing-orders/customer-search" do
    handle_customer_search(params[:customer_text_field])
end
