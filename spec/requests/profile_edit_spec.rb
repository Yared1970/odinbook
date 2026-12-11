
require "rails_helper"

RSpec.describe "Profile editing", type: :request do
  let(:user) do
    User.create!(
      username: "alice",
      email: "alice@example.com",
      password: "password123"
    )
  end

  before do
    sign_in user
  end

  describe "GET /users/edit" do
    it "displays the profile editing form" do
      get edit_user_registration_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Edit Profile")
    end
  end

  describe "PUT /users" do
    it "updates the username and biography" do
      put user_registration_path, params: {
        user: {
          username: "alice_updated",
          bio: "I am learning Ruby on Rails.",
          current_password: "password123"
        }
      }

      expect(response).to have_http_status(:redirect)

      user.reload

      expect(user.username).to eq("alice_updated")
      expect(user.bio).to eq("I am learning Ruby on Rails.")
    end

    it "rejects an incorrect current password" do
      put user_registration_path, params: {
        user: {
          username: "wrong_update",
          current_password: "incorrect_password"
        }
      }

      expect(user.reload.username).to eq("alice")
    end
  end
end
