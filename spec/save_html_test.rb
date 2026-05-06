require_relative 'spec_helper'

RSpec.describe "Debug HTML" do
  it "saves the page HTML" do
    empty_database
    search_acceptance_tests
    
    visit "/barista-dashboard/customer-search"
    
    File.write('/tmp/test_page.html', page.html)
    puts "\n=== HTML saved to /tmp/test_page.html ==="
    puts "Page title: #{page.title}"
    puts "Has 'Alice': #{page.has_content?('Alice')}"
    puts "Has 'No customers found': #{page.has_content?('No customers found')}"
  end
end
