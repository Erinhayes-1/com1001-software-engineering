require "require_all"
require "sinatra"

set :bind, "0.0.0.0"
set :port, 4567
set :host_authorization, { permitted_hosts: [] }

require_all "controllers"
require_relative "helpers/helpers"
require_relative "db/db"
require_all "models"

enable :sessions

get "/" do
    erb :all_user_landing_page
end

get "/barista-dashboard" do
    erb :barista_dashboard
end

get "/admin-dashboard" do
    erb :admin_dashboard
end

get "/manager-dashboard" do
    erb :manager_dashboard
end

get "/customer-dashboard" do
    erb :customer_dashboard
end

get '/customer-dashboard/in-store-item-menu' do
  erb :in_store_items_menu
end


