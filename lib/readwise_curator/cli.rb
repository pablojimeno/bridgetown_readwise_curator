# frozen_string_literal: true

require "thor"
require "tty-prompt"
require "tty-reader"
require "json"
require_relative "cli_helpers"

# Environment variables are expected to be loaded by the host application

module ReadwiseCurator
  class CLI < Thor
    include CLIHelpers

    def self.exit_on_failure?
      true
    end

    desc "curate", "Interactively curate Readwise highlights"
    default_task :curate

    def curate
      prompt = TTY::Prompt.new
      site = setup_site

      loop do
        action = prompt_for_action

        case action
        when :browse
          browse_resources(prompt, site)
        when :search
          search_resources(prompt, site)
        when :update
          update_readwise_data(site)
        when :quit
          Bridgetown.logger.info "Goodbye!"
          exit
        end
      end
    end

    private

    def setup_site
      site = Bridgetown::Site.new(Bridgetown.configuration)
      site.read
      site
    end

    def prompt_for_action
      TTY::Prompt.new.select("What would you like to do?", [
        { name: "» Browse resources", value: :browse },
        { name: "» Search resources", value: :search },
        { name: "» Update Readwise data", value: :update },
        { name: "» Quit", value: :quit },
      ])
    end

    def update_readwise_data(site)
      builder = ReadwiseCurator::Builder.new(site)
      builder.build
      Bridgetown.logger.info "Books data updated."
    end

    def browse_resources(prompt, site)
      service = create_highlight_service(site)
      choices = build_book_choices(site)

      loop do
        book_id = select_book_with_pagination(prompt, choices)

        # Handle special return values
        return if book_id == :back_to_menu

        highlights = fetch_book_highlights(service, book_id)

        if highlights.empty?
          handle_empty_highlights
          prompt.keypress("Press any key to continue...")
          next
        end

        selected_highlight_ids = select_highlights(prompt, service, book_id, highlights)

        next if selected_highlight_ids.nil?

        save_selected_highlights(service, book_id, highlights, selected_highlight_ids)
        return
      end
    end

    def search_resources(prompt, site)
      service = create_highlight_service(site)
      choices = build_book_choices(site)
      search_result = search_books(prompt, choices)
      return unless search_result.is_a?(Integer)

      highlights = fetch_book_highlights(service, search_result)

      if highlights.empty?
        handle_empty_highlights
        return
      end

      selected_highlight_ids = select_highlights(prompt, service, search_result, highlights)
      return if selected_highlight_ids.nil?

      save_selected_highlights(service, search_result, highlights, selected_highlight_ids)
    end

    def select_book_with_pagination(_prompt, choices)
      reader = TTY::Reader.new
      paginator = BookPaginator.new(choices)

      loop do
        display_pagination_page(paginator, choices)
        key = reader.read_keypress(nonblock: false)
        result = handle_pagination_input(key, paginator)
        return result if result
      end
    end

    def display_pagination_page(paginator, choices)
      clear_screen
      show_pagination_header(
        choices, paginator.current_page, paginator.total_pages, paginator.page_size
      )
      display_page_items(paginator)
      display_pagination_instructions
    end

    def display_page_items(paginator)
      page_items = paginator.send(:page_choices)
      page_items.each_with_index do |item, index|
        Bridgetown.logger.info "[#{index}] #{item[:name]}"
      end
    end

    def display_pagination_instructions
      Bridgetown.logger.info "\nPress: [0-9] to select resource, [j/k] to paginate, " \
                             "[↩︎ Enter] to go back to the menu"
    end

    def handle_pagination_input(key, paginator)
      case key
      when "j"
        handle_next_page(paginator)
      when "k"
        handle_prev_page(paginator)
      when %r{^[0-9]$}
        handle_number_selection(key, paginator)
      when "\r", "\n"
        :back_to_menu
      when "q"
        exit
      end
    end

    def handle_next_page(paginator)
      return unless paginator.current_page < paginator.total_pages - 1

      paginator.handle_selection(:next_page)
    end

    def handle_prev_page(paginator)
      return unless paginator.current_page.positive?

      paginator.handle_selection(:prev_page)
    end

    def handle_number_selection(key, paginator)
      idx = key.to_i
      page_items = paginator.send(:page_choices)
      selected_item = page_items[idx]
      selected_item[:value] if selected_item
    end

    class BookPaginator
      attr_reader :choices, :current_page, :page_size

      def initialize(choices, page_size = 10)
        @choices = choices || []
        @page_size = page_size
        @current_page = 0
      end

      def total_pages
        return 1 if @choices.empty?

        (@choices.length.to_f / @page_size).ceil
      end

      def handle_selection(selection)
        case selection
        when :prev_page
          @current_page = [@current_page - 1, 0].max
        when :next_page
          @current_page = [@current_page + 1, total_pages - 1].min
        else
          return selection # Book selection
        end
        nil # Continue pagination
      end

      private

      def page_choices
        return [] if @choices.empty?

        start_idx = @current_page * @page_size
        end_idx = [start_idx + @page_size - 1, @choices.length - 1].min
        @choices[start_idx..end_idx] || []
      end
    end

    def search_books(prompt, choices)
      search_term = prompt.ask("Enter search term (title or author):") do |q|
        q.required(true)
      end

      filtered_choices = filter_choices_by_search_term(choices, search_term)

      if filtered_choices.empty?
        handle_empty_search_results(prompt, choices, search_term)
      else
        display_search_results(prompt, choices, filtered_choices, search_term)
      end
    end

    def filter_choices_by_search_term(choices, search_term)
      choices.select do |choice|
        matches_title_or_author?(choice, search_term)
      end
    end

    def matches_title_or_author?(choice, search_term)
      matches_title?(choice, search_term) || matches_author?(choice, search_term)
    end

    def matches_title?(choice, search_term)
      choice[:title]&.downcase&.include?(search_term.downcase) || false
    end

    def matches_author?(choice, search_term)
      choice[:author]&.downcase&.include?(search_term.downcase) || false
    end

    def handle_empty_search_results(prompt, _choices, search_term)
      Bridgetown.logger.info "No books found matching '#{search_term}'"
      prompt.keypress("Press any key to continue...")
      # Return nil to go back to main menu instead of browse resources
      nil
    end

    def display_search_results(prompt, choices, filtered_choices, search_term)
      clear_screen
      Bridgetown.logger.info "\n🔍 Search results for '#{search_term}' " \
                             "(#{filtered_choices.length} found)\n\n"

      search_choices = filtered_choices + [{ name: "← Back to full list", value: :back }]
      selection = prompt.select("Select a book:", search_choices)

      selection == :back ? select_book_with_pagination(prompt, choices) : selection
    end

    def create_highlight_service(site)
      ReadwiseCurator::HighlightService.new(site)
    end

    def fetch_book_highlights(service, book_id)
      service.fetch_highlights_for_book(book_id)
    end

    def build_book_choices(site)
      books = site.data.dig("readwise", "books", "results") || []
      books.map do |book|
        slug = book["slug"]
        has_page = File.exist?(File.join(site.root_dir, "src/_books/#{slug}.md"))

        category_icon = get_category_icon(book["category"])
        page_indicator = has_page ? "* " : ""

        label = "#{category_icon} #{page_indicator}#{book["title"]} by #{book["author"]}"
        { name: label, value: book["id"], title: book["title"], author: book["author"] }
      end
    end

    def select_highlights(prompt, service, book_id, highlights)
      selected_ids = load_existing_selections(service, book_id)
      highlight_choices = build_highlight_choices(highlights, selected_ids)

      Bridgetown.logger.info "\n📖 Found #{highlights.length} highlights for this book. " \
                             "Select highlights to curate:"

      result = prompt.multi_select("", highlight_choices,
                                   per_page: 10, echo: false,
                                   symbols: { marker: "‣", radio_on: "⬢", radio_off: "⬡" })

      Bridgetown.logger.info "\nUse [↑/↓] to navigate, [SPACE] to select/deselect, " \
                             "[↩︎ ENTER] when ✅ done."
      Bridgetown.logger.info "Press [Ctrl+C] to go back to book selection."
      result
    rescue TTY::Reader::InputInterrupt
      # User pressed Ctrl+C, return nil to go back to book selection
      nil
    end

    def load_existing_selections(service, book_id)
      service.load_existing_selections(book_id)
    end

    def build_highlight_choices(highlights, selected_ids)
      highlights.map do |h|
        snippet = h["text"][0, 80]
        snippet += "..." if h["text"].length > 80
        {
          name: snippet,
          value: h["id"],
          checked: selected_ids.include?(h["id"]),
        }
      end
    end

    def save_selected_highlights(service, book_id, highlights, selected_highlight_ids)
      return handle_no_selection if selected_highlight_ids.empty?

      curated_highlights = filter_selected_highlights(highlights, selected_highlight_ids)
      saved_file = save_highlights_to_file(service, book_id, curated_highlights)
      log_save_success(saved_file)
    end

    def filter_selected_highlights(highlights, selected_ids)
      highlights.select { |h| selected_ids.include?(h["id"]) }
    end

    def save_highlights_to_file(service, book_id, highlights)
      service.save_curated_highlights(book_id, highlights)
    end
  end
end
