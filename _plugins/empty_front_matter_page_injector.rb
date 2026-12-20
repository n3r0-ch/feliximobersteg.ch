# frozen_string_literal: true

EMPTY_FRONT_MATTER = <<~JEKYLL
  ---
  ---

JEKYLL

# Inject empty front matter in pages that don't have any
Jekyll::Hooks.register :site, :after_init do |site|
  Dir.glob(File.join(site.source, '_pages', '**', '*.md')).each do |filename|
    raw_page_content = File.read(filename)
    unless raw_page_content.start_with?('---')
      raw_page_content.prepend(EMPTY_FRONT_MATTER)
      File.write(filename, raw_page_content)
    end
  end
end
