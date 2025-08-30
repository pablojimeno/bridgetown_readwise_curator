# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/readwise_curator/cli"
require "tty-prompt"

class TestCLIPagination < Minitest::Test
  def setup
    @cli = ReadwiseCurator::CLI.new
    @mock_choices = (1..25).map do |i|
      {
        name: "📚 Book #{i} by Author #{i}",
        value: i,
        title: "Book #{i}",
        author: "Author #{i}",
      }
    end
    @paginator = @cli.class::BookPaginator.new(@mock_choices)
  end

  def test_paginator_handle_selection_next_page
    result = @paginator.handle_selection(:next_page)
    assert_nil result
    assert_equal 1, @paginator.current_page
  end

  def test_paginator_handle_selection_prev_page
    # Move to page 2 first
    @paginator.handle_selection(:next_page)
    @paginator.handle_selection(:next_page)

    result = @paginator.handle_selection(:prev_page)
    assert_nil result
    assert_equal 1, @paginator.current_page
  end

  def test_paginator_handle_selection_book_selection
    book_id = 123
    result = @paginator.handle_selection(book_id)
    assert_equal book_id, result
  end

  def test_paginator_page_choices_first_page
    page_choices = @paginator.send(:page_choices)

    assert_equal 10, page_choices.length
    assert_equal "📚 Book 1 by Author 1", page_choices.first[:name]
    assert_equal "📚 Book 10 by Author 10", page_choices.last[:name]
  end

  def test_paginator_page_choices_second_page
    @paginator.handle_selection(:next_page)
    page_choices = @paginator.send(:page_choices)

    assert_equal 10, page_choices.length
    assert_equal "📚 Book 11 by Author 11", page_choices.first[:name]
    assert_equal "📚 Book 20 by Author 20", page_choices.last[:name]
  end

  def test_paginator_page_choices_last_page
    @paginator.handle_selection(:next_page)
    @paginator.handle_selection(:next_page)
    page_choices = @paginator.send(:page_choices)

    assert_equal 5, page_choices.length
    assert_equal "📚 Book 21 by Author 21", page_choices.first[:name]
    assert_equal "📚 Book 25 by Author 25", page_choices.last[:name]
  end

  def test_paginator_boundary_navigation_first_page
    # On first page, should not go below 0
    @paginator.handle_selection(:prev_page)
    assert_equal 0, @paginator.current_page
  end

  def test_paginator_boundary_navigation_last_page
    # Navigate to last page
    (@paginator.total_pages - 1).times { @paginator.handle_selection(:next_page) }
    last_page = @paginator.current_page

    # Try to go beyond last page
    @paginator.handle_selection(:next_page)
    assert_equal last_page, @paginator.current_page
  end

  def test_paginator_navigation_between_pages
    # Test navigation through multiple pages
    @paginator.handle_selection(:next_page)
    assert_equal 1, @paginator.current_page

    @paginator.handle_selection(:next_page)
    assert_equal 2, @paginator.current_page

    @paginator.handle_selection(:prev_page)
    assert_equal 1, @paginator.current_page
  end

  def test_paginator_flow_simulation
    # Simulate the pagination flow without actual user interaction
    assert_equal 0, @paginator.current_page

    # Simulate selecting "Next page"
    result = @paginator.handle_selection(:next_page)
    assert_nil result # Should return nil for navigation
    assert_equal 1, @paginator.current_page

    # Verify the new page has correct content
    page_choices = @paginator.send(:page_choices)
    assert_equal "📚 Book 11 by Author 11", page_choices.first[:name]
  end

  def test_paginator_total_pages
    assert_equal 3, @paginator.total_pages
  end

  def test_paginator_book_selection_returns_value
    # Test that selecting a book returns the book ID
    result = @paginator.handle_selection(5)
    assert_equal 5, result
  end

  def test_paginator_empty_choices
    empty_paginator = @cli.class::BookPaginator.new([])
    assert_equal 1, empty_paginator.total_pages
    assert_equal 0, empty_paginator.current_page
  end
end
