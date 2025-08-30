# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "json"
require_relative "../lib/readwise_curator/highlight_service"

# Simple mock config class to replace OpenStruct
class MockConfig
  def initialize
    @data = {}
  end

  def method_missing(method_name, *args)
    if method_name.to_s.end_with?("=")
      @data[method_name.to_s.chomp("=")] = args.first
    else
      @data[method_name.to_s]
    end
  end

  def respond_to_missing?(_method_name, _include_private = false)
    true
  end
end

# Mock site class with proper attr_reader/attr_writer
class MockSite
  attr_accessor :root_dir

  def initialize(root_dir = "/tmp")
    @root_dir = root_dir
  end

  def config
    MockConfig.new
  end
end

class TestHighlightService < Minitest::Test
  def setup
    @mock_site = MockSite.new
    @service = ReadwiseCurator::HighlightService.new(@mock_site, api_key: "test_key")
  end

  def test_service_initialization
    assert_instance_of ReadwiseCurator::HighlightService, @service
    assert_equal "test_key", @service.api_key
  end

  def test_save_curated_highlights
    highlights = [
      { "id" => 1, "text" => "Test highlight", "note" => "", "highlighted_at" => "2023-01-01" },
    ]

    Dir.mktmpdir do |tmpdir|
      mock_site = MockSite.new(tmpdir)
      service = ReadwiseCurator::HighlightService.new(mock_site, api_key: "test_key")
      result = service.save_curated_highlights(123, highlights)

      assert File.exist?(result)
      saved_data = JSON.parse(File.read(result))
      assert_equal 1, saved_data.length
      assert_equal "Test highlight", saved_data.first["text"]
    end
  end

  def test_load_existing_selections_empty
    Dir.mktmpdir do |tmpdir|
      mock_site = MockSite.new(tmpdir)
      service = ReadwiseCurator::HighlightService.new(mock_site, api_key: "test_key")
      result = service.load_existing_selections(123)
      assert_equal [], result
    end
  end
end
