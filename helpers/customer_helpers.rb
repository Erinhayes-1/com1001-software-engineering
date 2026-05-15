def current_customer_id
    session[:customer_id]
end

def require_customer_login
    redirect "/log-in" if session[:customer_id].nil?
end

def calculate_cart_total(cart_items)
    cart_items.sum do |item|
        item[:Price].to_f * item[:Quantity].to_i
    end
end

def favourite_item_ids(customer_id)
    DB[:Favourites]
        .where(CustomerID: customer_id)
        .select_map(:ItemID)
        .map(&:to_i)
end

def assign_help_queue(issue_type)
    issue_type == "Refund" ? "Barista" : "Admin"
end