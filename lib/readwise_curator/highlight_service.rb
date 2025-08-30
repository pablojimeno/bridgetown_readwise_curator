# frozen_string_literal: true

require "net/http"
require "uri"
require "json"
require "fileutils"

module ReadwiseCurator
  class HighlightService
    attr_reader :site, :api_key

    def initialize(site, options = {})
      @site = site
      @api_key = options[:api_key] || site.config.readwise_curator&.api_key || ENV.fetch(
        "READWISE_TOKEN", nil
      )
      raise "Readwise API key not configured" unless @api_key
    end

    def fetch_highlights_for_book(book_id)
      highlights = []
      next_url = "https://readwise.io/api/v2/highlights/?book_id=#{book_id}"

      while next_url
        response = make_request(next_url)
        highlights.concat(response["results"])
        next_url = response["next"]
      end

      highlights
    end

    def save_curated_highlights(book_id, highlights)
      curated_dir = File.join(site.root_dir, "src/_data/readwise/curated_highlights")
      FileUtils.mkdir_p(curated_dir)

      curated_file = File.join(curated_dir, "#{book_id}.json")
      minimal = highlights.map { |h| h.slice("id", "text", "note", "highlighted_at") }

      File.write(curated_file, JSON.pretty_generate(minimal))
      curated_file
    end

    def load_existing_selections(book_id)
      curated_dir = File.join(site.root_dir, "src/_data/readwise/curated_highlights")
      curated_file = File.join(curated_dir, "#{book_id}.json")

      return [] unless File.exist?(curated_file)

      JSON.parse(File.read(curated_file)).map { |h| h["id"] }
    end

    private

    def make_request(url)
      uri = URI(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      request = Net::HTTP::Get.new(uri)
      request["Authorization"] = "Token #{@api_key}"

      response = http.request(request)
      JSON.parse(response.body)
    end
  end
end
