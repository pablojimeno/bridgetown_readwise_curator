# frozen_string_literal: true

require "minitest/autorun"
require "net/http"
require_relative "../lib/readwise_curator/highlight_service"

class TestErrorHandling < Minitest::Test
  def setup
    @mock_site = MockSite.new
  end

  def test_missing_api_token_raises_error
    # Test that missing API token raises appropriate error
    assert_raises(RuntimeError) do
      ReadwiseCurator::HighlightService.new(@mock_site, api_key: nil)
    end
  end

  def test_empty_api_token_does_not_raise_error
    # Empty string is truthy in Ruby, so this should not raise an error
    service = ReadwiseCurator::HighlightService.new(@mock_site, api_key: "")
    assert_equal "", service.api_key
  end

  def test_invalid_book_id_handling
    service = ReadwiseCurator::HighlightService.new(@mock_site, api_key: "test_key")

    # Test with nil book_id
    result = service.load_existing_selections(nil)
    assert_equal [], result

    # Test with invalid book_id
    result = service.load_existing_selections("invalid")
    assert_equal [], result
  end

  def test_file_system_error_handling
    # Test saving to invalid directory (should handle gracefully)
    highlights = [{ "id" => 1, "text" => "Test" }]

    # Mock a site with invalid root_dir
    invalid_site = MockSite.new("/invalid/nonexistent/path")
    invalid_service = ReadwiseCurator::HighlightService.new(invalid_site, api_key: "test_key")

    # Should raise a file system error when trying to create invalid directory
    assert_raises(Errno::EACCES, Errno::ENOENT, Errno::EROFS) do
      invalid_service.save_curated_highlights(123, highlights)
    end
  end
end

# Reuse MockSite from test_highlight_service.rb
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
