# Run with bin/rails db:seed. Safe to run again.

# Two users to play each other. Their passwords are in the README, so never create them anywhere else.
if Rails.env.development?
  { "alice" => "quiet-harbour-42", "bob" => "rusty-anchor-17" }.each do |username, password|
    User.find_or_create_by!(username:) { |user| user.password = password }
  end
end
