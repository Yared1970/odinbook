
require "rails_helper"

RSpec.describe "Users", type: :request do
  let!(:alice) do
    User.create!(
      username: "alice",
      email: "alice@example.com",
      password: "password123"
    )
  end

  let!(:bob) do
    User.create!(
      username: "bob",
      email: "bob@example.com",
      password: "password123"
    )
  end

  describe "GET /users" do
    context "when signed in" do
      before do
        sign_in alice
      end

      it "displays profile pictures in the user list" do
        get users_path

      expect(response.body).to include(
        "gravatar.com/avatar/"
        )
      end


      it "returns a successful response" do
        get users_path

        expect(response).to have_http_status(:success)
      end

      it "displays other users" do
        get users_path

        expect(response.body).to include("bob")
      end

      it "does not display the current user" do
        get users_path

        expect(response.body).not_to include("alice")
      end
    end

    context "when not signed in" do
      it "redirects to the sign-in page" do
        get users_path

        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
