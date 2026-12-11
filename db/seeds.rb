
# db/seeds.rb

unless Rails.env.development?
  abort "These demo seeds are for development only."
end

puts "Creating Odinbook sample data..."

# 1. Create sample users

users_data = [
  {
    username: "seed_alma",
    email: "alma@odinbook.example.com",
    bio: "I enjoy reading, technology, and travel."
  },
  {
    username: "seed_bekele",
    email: "bekele@odinbook.example.com",
    bio: "Learning Ruby on Rails and web development."
  },
  {
    username: "seed_sara",
    email: "sara@odinbook.example.com",
    bio: "Interested in books, culture, and photography."
  }
]

users = users_data.map do |data|
  user = User.find_or_initialize_by(email: data[:email])

  if user.new_record?
    user.username = data[:username]
    user.bio = data[:bio]
    user.password = "password123"
    user.password_confirmation = "password123"
    user.save!
  end

  user
end

alma, bekele, sara = users

# 2. Create posts

posts_data = [
  [ alma, "Hello everyone! Welcome to my Odinbook profile." ],
  [ alma, "Today I started learning more about Ruby on Rails." ],
  [ bekele, "Rails associations are becoming much clearer to me." ],
  [ bekele, "I enjoy building web applications with PostgreSQL." ],
  [ sara, "Has anyone read an interesting book recently?" ],
  [ sara, "I am exploring photography and digital storytelling." ]
]

posts_data.each do |author, content|
  author.posts.find_or_create_by!(
    content: content,
    parent_id: nil
  )
end

# 3. Create replies

alma_post = alma.posts.find_by!(
  content: "Hello everyone! Welcome to my Odinbook profile."
)

bekele_post = bekele.posts.find_by!(
  content: "Rails associations are becoming much clearer to me."
)

sara_post = sara.posts.find_by!(
  content: "Has anyone read an interesting book recently?"
)

bekele.posts.find_or_create_by!(
  content: "Welcome to Odinbook, Alma!",
  parent: alma_post
)

sara.posts.find_or_create_by!(
  content: "I am learning Rails associations too.",
  parent: bekele_post
)

alma.posts.find_or_create_by!(
  content: "I recently enjoyed a book about programming.",
  parent: sara_post
)

# 4. Create likes

bekele.likes.find_or_create_by!(post: alma_post)
sara.likes.find_or_create_by!(post: alma_post)
alma.likes.find_or_create_by!(post: bekele_post)

# 5. Create follows

alma.active_follows.find_or_create_by!(followed: bekele)
alma.active_follows.find_or_create_by!(followed: sara)
bekele.active_follows.find_or_create_by!(followed: alma)

puts "Odinbook sample data created!"
puts "Users: #{User.count}"
puts "Posts (including replies): #{Post.count}"
puts "Likes: #{Like.count}"
puts "Follows: #{Follow.count}"
