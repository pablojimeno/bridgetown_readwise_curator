# frozen_string_literal: true

module ReadwiseCurator
  module CLIHelpers
    def clear_screen
      system("clear") || system("cls")
    end

    def show_pagination_header(choices, current_page, total_pages, page_size)
      start_item = (current_page * page_size) + 1
      end_item = [((current_page + 1) * page_size), choices.length].min

      Bridgetown.logger.info "\n📚 Readwise Library (#{choices.length} items)"
      Bridgetown.logger.info "Icons: 📚 Books • 📄 Articles • 🐦 Tweets • 🎧 Podcasts • 📋 Supplementals"
      Bridgetown.logger.info "* indicates existing page"
      Bridgetown.logger.info "Page #{current_page + 1}/#{total_pages} " \
                             "(showing #{start_item}-#{end_item})\n\n"
    end

    def display_book_count(count)
      Bridgetown.logger.info "\n📚 Found #{count} items in your Readwise library"
      Bridgetown.logger.info "Icons: 📚 Books • 📄 Articles • 🐦 Tweets • 🎧 Podcasts • 📋 Supplementals"
      Bridgetown.logger.info "* indicates existing page • Use ↑/↓ to navigate, ENTER to select\n\n"
    end

    def get_category_icon(category)
      case category&.downcase
      when "books"
        "📚"
      when "tweets"
        "🐦"
      when "podcasts"
        "🎧"
      when "supplementals"
        "📋"
      else
        "📄"
      end
    end

    def handle_empty_highlights
      Bridgetown.logger.info "\n📖 Found 0 highlights for this book"
      Bridgetown.logger.info "This book has no highlights to curate."
    end

    def display_highlight_instructions(highlight_count)
      Bridgetown.logger.info "\n📖 Found #{highlight_count} highlights for this book"
      Bridgetown.logger.info "Use [↑/↓] to navigate, [SPACE] to select/deselect, " \
                             "[↩︎ ENTER] when ✅ done."
      Bridgetown.logger.info "Press [Ctrl+C] to go back to book selection.\n\n"
    end

    def handle_no_selection
      Bridgetown.logger.info "No highlights selected."
    end

    def log_save_success(saved_file)
      Bridgetown.logger.info "Curated highlights saved to #{saved_file}."
    end
  end
end
