# frozen_string_literal: true
class BidirectionalLinksGenerator < Jekyll::Generator
  def generate(site)
    all_pages = site.pages.select { |page| page.path.start_with?('_pages/') }

    link_extension = !!site.config["use_html_extension"] ? '.html' : ''

    # Convert all Wiki/Roam-style double-bracket link syntax to plain HTML
    # anchor tag elements (<a>) with "internal-link" CSS class
    all_pages.each do |current_page|
      all_pages.each do |page_potentially_linked_to|
        page_filename_regexp_pattern = Regexp.escape(
          File.basename(
            page_potentially_linked_to.basename,
            File.extname(page_potentially_linked_to.basename)
          )
        ).gsub('\_', '[ _]').gsub('\-', '[ -]').capitalize

        title_from_data = page_potentially_linked_to.data['title']
        title_from_data = Regexp.escape(title_from_data) if title_from_data

        new_href = "#{page_potentially_linked_to.url}#{link_extension}"
        anchor_tag = "<a class='internal-link' href='#{new_href}'>\\1</a>"

        # Replace double-bracketed links with label using page filename
        # [[cats|this is a link to the page about cats]]
        current_page.content.gsub!(
          /\[\[#{page_filename_regexp_pattern}\|(.+?)(?=\])\]\]/i,
          anchor_tag
        )

        if title_from_data
          # Replace double-bracketed links with label using page title
          # [[A page about cats|this is a link to the page about cats]]
          current_page.content.gsub!(
            /\[\[#{title_from_data}\|(.+?)(?=\])\]\]/i,
            anchor_tag
          )

          # Replace double-bracketed links using page title
          # [[a page about cats]]
          current_page.content.gsub!(
            /\[\[(#{title_from_data})\]\]/i,
            anchor_tag
          )
        end

        # Replace double-bracketed links using page filename
        # [[cats]]
        current_page.content.gsub!(
          /\[\[(#{page_filename_regexp_pattern})\]\]/i,
          anchor_tag
        )
      end

      # At this point, all remaining double-bracket-wrapped words are
      # pointing to non-existing pages, so let's turn them into disabled
      # links by greying them out and changing the cursor
      current_page.content = current_page.content.gsub(
        /\[\[([^\]]+)\]\]/i, # match on the remaining double-bracket links
        <<~HTML.delete("\n") # replace with this HTML (\\1 is what was inside the brackets)
          <span title='There is no page that matches this link.' class='invalid-link'>
            <a href="/404">
              <span class='invalid-link-brackets'>[[</span>
              \\1
              <span class='invalid-link-brackets'>]]</span>
            </a>
          </span>
        HTML
      )
    end

    # Identify backlinks from pages visible in the sidebar and add them to each page
    sidebar_pages = all_pages.select { |page| page.data['show_in_sidebar'] != false }

    all_pages.each do |current_page|
      target_url = current_page.url
      pages_linking_to_current_page = sidebar_pages.filter do |e|
        next false if e.url == target_url

        if target_url == '/'
          e.content.include?("href='#{target_url}#{link_extension}'")
        else
          e.content.include?(target_url)
        end
      end

      current_page.data['backlinks'] = pages_linking_to_current_page
    end
  end
end
