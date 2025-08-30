# frozen_string_literal: true

require "json"
require "fileutils"

module ReadwiseCurator
  class Builder < Bridgetown::Builder
    priority :low # Run after config load, but early

    def build
      api_key = config.readwise_curator&.api_key || ENV.fetch("READWISE_TOKEN", nil)
      raise "Readwise API key not configured" unless api_key

      all_books = fetch_all_books(api_key)
      books_data = JSON.pretty_generate({
        "count"    => all_books.length,
        "next"     => nil,
        "previous" => nil,
        "results"  => all_books,
      })

      # Write consolidated response to _data/readwise/books.json
      data_dir = File.join(site.root_dir, "src/_data/readwise")
      FileUtils.mkdir_p(data_dir)
      File.write(File.join(data_dir, "books.json"), books_data)
    end

    private

    def fetch_all_books(api_key)
      all_books = []
      next_url = "https://readwise.io/api/v2/books/"

      while next_url
        response = get(next_url, headers: { "Authorization" => "Token #{api_key}" }) do |data|
          data
        end

        all_books.concat(response["results"])
        next_url = response["next"]
      end

      all_books
    end
  end
end
