# frozen_string_literal: true

require_relative "lib/readwise_curator/version"

Gem::Specification.new do |spec|
  spec.name          = "bridgetown_readwise_curator"
  spec.version       = ReadwiseCurator::VERSION
  spec.author        = "Pablo Jimeno"
  spec.email         = "hello@pablojimeno.com"
  spec.summary       = "Curate Readwise highlights for Bridgetown sites"
  spec.description   = "A Bridgetown plugin that provides an interactive CLI to curate and manage Readwise highlights directly within your Bridgetown site."
  spec.homepage      = "https://github.com/pablojimeno/bridgetown_readwise_curator"
  spec.license       = "MIT"

  spec.files         = `git ls-files -z`.split("\x0").reject { |f| f.match(%r!^(test|script|spec|features|frontend)/!) }
  spec.test_files    = spec.files.grep(%r!^test/!)
  spec.require_paths = ["lib"]
  spec.metadata         = {
    "bridgetown_plugin" => "true",
    "source_code_uri" => spec.homepage,
    "bug_tracker_uri" => "#{spec.homepage}/issues",
    "changelog_uri"   => "#{spec.homepage}/releases",
    "homepage_uri"    => spec.homepage
  }
  
  spec.required_ruby_version = ">= 2.7.0"

  spec.add_dependency "bridgetown", ">= 2.0.0.beta5", "< 3.0"
  spec.add_dependency "tty-prompt", "~> 0.23"

  spec.add_development_dependency "bundler"
  spec.add_development_dependency "rake", ">= 13.0"
  spec.add_development_dependency "rubocop-bridgetown", "~> 0.3"
end
