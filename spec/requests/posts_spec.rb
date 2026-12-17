
require "rails_helper"

RSpec.describe "Posts", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) do
    User.create!(
      username: "john",
      email: "john@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  before do
    sign_in user
  end

  describe "GET /posts" do
    it "returns a successful response" do
      get posts_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /posts/:id" do
    it "returns a successful response" do
      post = user.posts.create!(
        content: "Hello Odinbook!"
      )

      get post_path(post)

      expect(response).to have_http_status(:ok)
    end
  end


describe "GET /posts/new" do
  it "displays the new post form" do
    get new_post_path

    expect(response).to have_http_status(:ok)
  end
end

describe "POST /posts" do
  it "creates a post for the signed-in user" do
    expect {
      post posts_path, params: {
        post: { content: "Hello Odinbook!" }
      }
    }.to change(Post, :count).by(1)

    expect(Post.last.user).to eq(user)
    expect(response).to redirect_to(post_path(Post.last))
  end

  it "does not save a post without content" do
    expect {
      post posts_path, params: {
        post: { content: "" }
      }
    }.not_to change(Post, :count)

    expect(response).to have_http_status(:unprocessable_content)
  end
end


describe "Personalized feed" do
  it "shows posts from followed users" do
    john = User.create!(
      username: "followed_john",
      email: "followed_john@example.com",
      password: "password123"
    )

    john.posts.create!(
      content: "John's followed post"
    )

    user.active_follows.create!(followed: john)

    get posts_path

    expect(response.parsed_body.text).to include("John's followed post")
  end

  it "does not show posts from users not followed" do
    david = User.create!(
      username: "unfollowed_david",
      email: "unfollowed_david@example.com",
      password: "password123"
    )

    david.posts.create!(
      content: "David's unrelated post"
    )

    get posts_path

    expect(response.body).not_to include("David's unrelated post")
  end

  it "shows the signed-in user's own posts" do
    user.posts.create!(
      content: "My own Odinbook post"
    )

    get posts_path

    expect(response.body).to include("My own Odinbook post")
  end

  it "does not show replies in the main feed" do
    parent = user.posts.create!(
      content: "Original post"
    )

    user.posts.create!(
      content: "Reply to original",
      parent: parent
    )

    get posts_path

    expect(response.body).to include("Original post")
    expect(response.body).not_to include("Reply to original")
  end
end


describe "Editing and deleting posts" do
  let(:own_post) do
    user.posts.create!(content: "Original content")
  end

  let(:other_user) do
    User.create!(
      username: "another_user",
      email: "another@example.com",
      password: "password123"
    )
  end

  let(:other_post) do
    other_user.posts.create!(content: "Someone else's post")
  end

  describe "GET /posts/:id/edit" do
    it "allows the author to open the edit form" do
      get edit_post_path(own_post)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Edit Post")
    end

    it "prevents editing another user's post" do
      get edit_post_path(other_post)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /posts/:id" do
    it "allows the author to update a post" do
      patch post_path(own_post),
            params: { post: { content: "Updated content" } }

      expect(own_post.reload.content).to eq("Updated content")
      expect(response).to redirect_to(post_path(own_post))
    end

    it "rejects an empty post" do
      patch post_path(own_post),
            params: { post: { content: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(own_post.reload.content).to eq("Original content")
    end

    it "prevents updating another user's post" do
      patch post_path(other_post),
            params: { post: { content: "Unauthorized change" } }

      expect(response).to have_http_status(:not_found)
      expect(other_post.reload.content).to eq("Someone else's post")
    end
  end

  describe "DELETE /posts/:id" do
    it "allows the author to delete a post" do
      own_post

      expect {
        delete post_path(own_post)
      }.to change(Post, :count).by(-1)

      expect(response).to redirect_to(posts_path)
    end

    it "deletes associated replies and likes" do
      reply = user.posts.create!(
        content: "A reply",
        parent: own_post
      )
      like = user.likes.create!(post: own_post)

      delete post_path(own_post)

      expect(Post.exists?(own_post.id)).to be(false)
      expect(Post.exists?(reply.id)).to be(false)
      expect(Like.exists?(like.id)).to be(false)
    end

    it "prevents deleting another user's post" do
      other_post

      expect {
        delete post_path(other_post)
      }.not_to change(Post, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end


describe "Feed pagination" do
  before do
    7.times do |number|
      user.posts.create!(
        content: "Pagination post #{number + 1}"
      )
    end
  end

  it "displays only five posts on the first page" do
    get posts_path

    expect(response).to have_http_status(:ok)

    posts = response.body.scan(/Pagination post \d+/)

    expect(posts.length).to eq(5)
    expect(posts).to include("Pagination post 7")
    expect(posts).not_to include("Pagination post 1")
    expect(response.body).to include("Next")
  end

  it "displays the remaining posts on page two" do
    get posts_path(page: 2)

    expect(response).to have_http_status(:ok)

    posts = response.body.scan(/Pagination post \d+/)

    expect(posts.length).to eq(2)
    expect(posts).to include("Pagination post 1")
    expect(posts).to include("Pagination post 2")
    expect(posts).not_to include("Pagination post 7")
    expect(response.body).to include("Previous")
  end

  it "uses the first page for invalid page numbers" do
    get posts_path(page: -5)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Page 1 of 2")
  end
end
end
