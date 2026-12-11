
module UsersHelper
  def gravatar_url(user, size: 80)
    email = user.email.strip.downcase
    hash = Digest::SHA256.hexdigest(email)

    "https://gravatar.com/avatar/#{hash}?s=#{size}&d=mp"
  end

  def avatar_for(user, size: 48)
    if user.avatar.attached?
      image_tag user.avatar.variant(
            resize_to_fill: [ size, size ]
          ),
                width: size,
                height: size,
                class: "user-avatar",
                alt: "#{user.username}'s profile picture"
    else
      image_tag gravatar_url(user, size: size),
                width: size,
                height: size,
                class: "user-avatar",
                alt: "#{user.username}'s profile picture"
    end
  end
end
