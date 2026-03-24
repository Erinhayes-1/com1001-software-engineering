get "/sign-up" do
    erb :sign_up
end

post "/sign-up" do
    erb :sign_up

    @customers = Customer.where(Email: params.fetch("email", ""))

    if @customers.empty?()
        puts "no customer"
    else 
        puts params.fetch("email", "")
    end
end

get "/log-in" do
    erb :log_in
end