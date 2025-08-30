# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2025-08-30

### Added
- Interactive CLI for curating Readwise highlights with pagination
- Bridgetown plugin integration with `bin/bt readwise` command
- Highlight fetching from Readwise API with book selection
- Multi-select highlight curation with preview
- JSON data file generation in `src/_data/readwise/curated_highlights/`
- Book collection integration for Bridgetown sites
- Comprehensive test suite with 27 tests covering CLI, pagination, API integration, and error handling
- Automation script for easy plugin installation
- Support for environment variable and site config API key configuration

### Features
- **CLI Interface**: Thor-based command-line interface with intuitive menus
- **Pagination**: Smart pagination for large book collections (10 items per page)
- **Highlight Selection**: Multi-select interface with preview and filtering
- **Data Integration**: Seamless integration with Bridgetown's data layer
- **Error Handling**: Robust error handling for API failures and missing configuration
- **Testing**: Full test coverage including unit, integration, and error handling tests
