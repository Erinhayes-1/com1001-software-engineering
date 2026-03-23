get "/sign-up" do
    erb :sign_up
end

post "/sign-up" do
    @customer = Customer.new
end

get "/log-in" do
    erb :log_in
end