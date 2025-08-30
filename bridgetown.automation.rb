# Bridgetown Readwise Curator Plugin Setup Automation
say_status :readwise, "Setting up Bridgetown Readwise Curator plugin..."

# Add the gem to Gemfile
add_gem "bridgetown_readwise_curator"

# Prompt for Readwise API token
api_token = ask "Please enter your Readwise API token (get it from https://readwise.io/access_token):"

# Create or update .env file with the API token
create_file ".env" do
  if File.exist?(".env")
    existing_content = File.read(".env")
    if existing_content.include?("READWISE_TOKEN")
      # Update existing token
      updated_content = existing_content.gsub(/READWISE_TOKEN=.*/, "READWISE_TOKEN=#{api_token}")
      updated_content
    else
      # Add token to existing file
      "#{existing_content.chomp}\nREADWISE_TOKEN=#{api_token}\n"
    end
  else
    # Create new .env file
    "READWISE_TOKEN=#{api_token}\n"
  end
end


# Add the readwise curator initializer
add_initializer :"bridgetown_readwise_curator" do
  <<~RUBY
    # Bridgetown Readwise Curator configuration
    # The API key will be automatically loaded from ENV['READWISE_TOKEN']
  RUBY
end

# Add gem require to config/boot.rb
create_file "config/boot.rb" do
  if File.exist?("config/boot.rb")
    existing_content = File.read("config/boot.rb")
    unless existing_content.include?("bridgetown_readwise_curator")
      "#{existing_content.chomp}\nrequire \"bridgetown_readwise_curator\"\n"
    else
      existing_content
    end
  else
    "# config/boot.rb\nrequire \"bridgetown_readwise_curator\"\n"
  end
end

# Ensure .env is in .gitignore
gitignore_content = File.exist?(".gitignore") ? File.read(".gitignore") : ""
unless gitignore_content.include?(".env")
  append_to_file ".gitignore", "\n# Environment variables\n.env\n"
end

# Create data directory for Readwise data
empty_directory "src/_data/readwise"

# Create books collection directory
empty_directory "src/_books"

say_status :readwise, "Plugin setup complete!"
say_status :readwise, "Run 'bundle install' to install dependencies"
say_status :readwise, ""
say_status :readwise, "IMPORTANT: Set up environment variables for READWISE_TOKEN"
say_status :readwise, "The .env file has been created, but you may need to:"
say_status :readwise, "1. Add 'dotenv' gem if you want to use .env files"
say_status :readwise, "2. Add 'init :dotenv' to config/initializers.rb"
say_status :readwise, "3. Or use your preferred environment management solution"
say_status :readwise, ""
say_status :readwise, "You can now run 'bin/bt readwise' to start curating highlights"
