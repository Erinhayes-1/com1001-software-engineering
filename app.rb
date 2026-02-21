require "require_all"
require "sinatra"

# Allow any hostname (needed behind Codio proxy)
set :host_authorization, { permitted_hosts: [] }

require_all "controllers"
require_relative "helpers/helpers"
require_relative "db/db"
require_all "models"

enable :sessions

get "/" do
    "Hello, World!"
end
