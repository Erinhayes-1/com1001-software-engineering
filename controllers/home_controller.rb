get "/" do

    customer_id = session[:customer_id]

    if customer_id
        loyalty = DB[:Loyalty]
            .where(CustomerID: customer_id)
            .first

        @stamp_count = loyalty ? loyalty[:StampCount].to_i : 0
        @logged_in = true
    
    else

        @stamp_count = nil
        @logged_in = false
    end

    erb :all_user_landing_page
end

