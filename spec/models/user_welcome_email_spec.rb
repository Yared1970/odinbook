
require "rails_helper"

RSpec.describe "User welcome email", type: :model do
  before do
    ActionMailer::Base.deliveries.clear
  end

  it "sends a welcome email when a user is created" do
    expect {
      User.create!(
        username: "newuser",
        email: "newuser@example.com",
        password: "password123"
      )
    }.to change {
      ActionMailer::Base.deliveries.count
    }.by(1)

    email = ActionMailer::Base.deliveries.last

    expect(email.to).to eq([ "newuser@example.com" ])
    expect(email.subject).to eq("Welcome to Odinbook!")
  end
end
