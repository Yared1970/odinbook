
require "rails_helper"

RSpec.describe UserMailer, type: :mailer do
  let(:user) do
    User.create!(
      username: "mary",
      email: "mary@example.com",
      password: "password123"
    )
  end

  describe "#welcome_email" do
    let(:email) do
      UserMailer.with(user: user).welcome_email
    end

    it "has the correct recipient" do
      expect(email.to).to eq([ "mary@example.com" ])
    end

    it "has the correct subject" do
      expect(email.subject).to eq("Welcome to Odinbook!")
    end

    it "includes the user's name" do
      expect(email.html_part.body.decoded).to include(
        "Welcome to Odinbook, mary!"
      )
    end
  end
end
