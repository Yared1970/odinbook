
require "rails_helper"

RSpec.describe "Avatar upload", type: :request do
  let(:user) do
    User.create!(
      username: "avatar_user",
      email: "avatar@example.com",
      password: "password123"
    )
  end

  before do
    sign_in user
  end

  it "allows a user to upload a profile picture" do
    image = fixture_file_upload(
      "avatar.png",
      "image/png"
    )

    put user_registration_path, params: {
      user: {
        avatar: image,
        current_password: "password123"
      }
    }

    expect(response).to have_http_status(:redirect)
    expect(user.reload.avatar).to be_attached
  end

  it "displays the uploaded picture on the profile" do
    File.open(
      Rails.root.join("spec/fixtures/files/avatar.png")
    ) do |file|
      user.avatar.attach(
        io: file,
        filename: "avatar.png",
        content_type: "image/png"
      )
    end

    get user_path(user)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(
      "/rails/active_storage/"
    )
  end
end
