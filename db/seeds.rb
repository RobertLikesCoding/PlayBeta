# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create Genres and Platforms first
Genre::GENRES.each do |genre|
  Genre.find_or_create_by(name: genre)
end

puts "created Genres"

Platform::PLATFORMS.each do |platform|
  Platform.find_or_create_by(name: platform)
end

puts "created Platforms"

# CREATE DEV USER ACCOUNTS
GameTester.find_or_create_by!(email: ENV["GAME_TESTER_EMAIL"]) do |tester|
  tester.password = ENV["GAME_TESTER_PASSWORD"]
  tester.password_confirmation = ENV["GAME_TESTER_PASSWORD"]
  tester.birthdate = Date.new(1990, 1, 1)
end
game_developer = GameDeveloper.find_or_create_by!(email: ENV["GAME_DEVELOPER_EMAIL"]) do |developer|
  developer.password = ENV["GAME_DEVELOPER_PASSWORD"]
  developer.password_confirmation = ENV["GAME_DEVELOPER_PASSWORD"]
end
FactoryBot.create_list(:submission, 3, game_developer: game_developer)

# fill db with tester accounts
FactoryBot.create_list(:game_tester, 100)

puts "created game testers"

# CREATE GAME DEVELOPERS WITH SUBMISSIONS
FactoryBot.create_list(:game_developer, 3)  do |dev, i|
  FactoryBot.create_list(:submission, Random.rand(5), game_developer: dev)
end

puts "created developers with submissions"
