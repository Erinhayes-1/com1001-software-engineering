get "/customer-dashboard" do
    secure_dashboard("customer")
    erb :customer_dashboard
end