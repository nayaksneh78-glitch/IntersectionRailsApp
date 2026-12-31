require "rails_helper"

RSpec.describe "InterSection routes", type: :routing do
  it "does not expose the retired Rails guest pages" do
    expect(get: "/properties/7").not_to be_routable
    expect(get: "/properties/7/city_gems/12").not_to be_routable
  end

  it "routes the JSON API and admin entry points" do
    expect(post: "/api/v1/property_neighbourhoods").to route_to("api/v1/property_neighbourhoods#create", format: :json)
    expect(patch: "/api/v1/city_gems/12").to route_to("api/v1/city_gems#update", id: "12", format: :json)
    expect(get: "/admin").to route_to("admin/dashboard#index")
  end
end
