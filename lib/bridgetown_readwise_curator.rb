# frozen_string_literal: true

require "bridgetown"

# Load core components
require_relative "readwise_curator/version"
require_relative "readwise_curator/cli_helpers"
require_relative "readwise_curator/builder"
require_relative "readwise_curator/highlight_service"
require_relative "readwise_curator/cli"

# Register CLI command
Bridgetown::Commands::Registrations.register do
  desc "readwise", "Interactively curate Readwise highlights"
  define_method :readwise do
    ReadwiseCurator::CLI.start(["curate"])
  end
end

# Configuration initializer
Bridgetown.initializer :bridgetown_readwise_curator do |config|
  config.readwise_curator ||= {}
  config.readwise_curator.api_key ||= ENV.fetch("READWISE_TOKEN", nil)
end
