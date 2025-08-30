# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/readwise_curator/cli"

class TestCLIRegistration < Minitest::Test
  def test_cli_class_exists
    assert defined?(ReadwiseCurator::CLI), "ReadwiseCurator::CLI class should be defined"
  end

  def test_cli_responds_to_curate
    cli = ReadwiseCurator::CLI.new
    assert_respond_to cli, :curate, "CLI should respond to curate method"
  end

  def test_cli_inherits_from_thor
    assert ReadwiseCurator::CLI < Thor, "CLI should inherit from Thor"
  end

  def test_cli_has_book_paginator_class
    assert defined?(ReadwiseCurator::CLI::BookPaginator), "BookPaginator class should be defined"
  end
end
