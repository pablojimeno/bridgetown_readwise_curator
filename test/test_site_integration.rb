# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "json"
require "fileutils"
require_relative "../lib/readwise_curator/highlight_service"

class TestSiteIntegration < Minitest::Test
  def test_data_directory_creation
    Dir.mktmpdir do |tmpdir|
      mock_site = MockSite.new(tmpdir)
      service = ReadwiseCurator::HighlightService.new(mock_site, api_key: "test_key")

      highlights = [
        { "id" => 1, "text" => "Test highlight", "note" => "", "highlighted_at" => "2023-01-01" },
      ]

      result_path = service.save_curated_highlights(123, highlights)

      # Verify directory structure was created
      data_dir = File.join(tmpdir, "src", "_data", "readwise")
      assert File.directory?(data_dir), "Data directory should be created"

      # Verify file was created in correct location
      assert File.exist?(result_path), "Highlights file should be created"
      assert result_path.include?("src/_data/readwise"), "File should be in correct directory"
    end
  end

  def test_curated_highlights_directory_creation
    Dir.mktmpdir do |tmpdir|
      mock_site = MockSite.new(tmpdir)
      service = ReadwiseCurator::HighlightService.new(mock_site, api_key: "test_key")

      highlights = [
        { "id" => 1, "text" => "Test highlight", "note" => "", "highlighted_at" => "2023-01-01" },
      ]

      service.save_curated_highlights(123, highlights)

      # Verify curated highlights directory structure
      curated_dir = File.join(tmpdir, "src", "_data", "readwise", "curated_highlights")
      assert File.directory?(curated_dir), "Curated highlights directory should be created"
    end
  end

  def test_json_file_format
    Dir.mktmpdir do |tmpdir|
      mock_site = MockSite.new(tmpdir)
      service = ReadwiseCurator::HighlightService.new(mock_site, api_key: "test_key")

      highlights = create_test_highlights
      result_path = service.save_curated_highlights(456, highlights)

      # Verify JSON format and content
      saved_data = JSON.parse(File.read(result_path))
      assert_equal 2, saved_data.length
      assert_equal "Test highlight", saved_data[0]["text"]
      assert_equal "Test note", saved_data[0]["note"]
      assert_equal "Second highlight", saved_data[1]["text"]
      assert_equal "", saved_data[1]["note"]
    end
  end

  private

  def create_test_highlights
    [
      {
        "id"             => 1,
        "text"           => "Test highlight",
        "note"           => "Test note",
        "highlighted_at" => "2023-01-01T12:00:00Z",
      },
      {
        "id"             => 2,
        "text"           => "Second highlight",
        "note"           => "",
        "highlighted_at" => "2023-01-02T12:00:00Z",
      },
    ]
  end

  def test_file_naming_convention
    Dir.mktmpdir do |tmpdir|
      mock_site = MockSite.new(tmpdir)
      service = ReadwiseCurator::HighlightService.new(mock_site, api_key: "test_key")

      highlights = [{ "id" => 1, "text" => "Test" }]
      result_path = service.save_curated_highlights(789, highlights)

      # Verify file naming follows actual pattern: book_id.json
      filename = File.basename(result_path)
      assert_equal "789.json", filename, "Filename should be book_id.json"
    end
  end
end

# Mock classes for testing
class MockSite
  attr_accessor :root_dir

  def initialize(root_dir = "/tmp")
    @root_dir = root_dir
  end

  def config
    MockConfig.new
  end
end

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
