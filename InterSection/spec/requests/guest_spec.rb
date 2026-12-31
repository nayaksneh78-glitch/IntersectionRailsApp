require "rails_helper"

RSpec.describe "Rails backend" do
  it "redirects the backend root to Active Admin" do
    get root_path

    expect(response).to redirect_to("/admin")
  end

  it "does not serve the retired Rails guest pages" do
    get "/properties/1"

    expect(response).to have_http_status(:not_found)
  end
end
