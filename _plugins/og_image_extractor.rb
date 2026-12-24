# frozen_string_literal: true
require 'nokogiri'

# Set page.image from the last <img> in converted page HTML if not already defined.
# In Jekyll 4, payload['page'] is built before :post_convert, so we capture it in :pre_render
# and update it once the page content has been converted to HTML in :post_convert.
module Jekyll
  module OgImageExtractor
    @page_payloads = {}

    def self.capture_payload(doc, payload)
      return unless doc.path.start_with?('_pages/')

      @page_payloads[doc.object_id] = payload['page'] if payload && payload['page']
    end

    def self.extract_image(doc)
      page_payload = @page_payloads.delete(doc.object_id)
      return unless doc.path.start_with?('_pages/')
      return if doc.data['image'] && !doc.data['image'].to_s.strip.empty?

      parsed_doc = Nokogiri::HTML::DocumentFragment.parse(doc.content)
      last_img = parsed_doc.css('img').last
      src = last_img&.attribute('src')&.value&.strip
      return unless src && !src.empty?

      doc.data['image'] = src
      page_payload['image'] = src if page_payload
    end
  end
end

Jekyll::Hooks.register :pages, :pre_render do |doc, payload|
  Jekyll::OgImageExtractor.capture_payload(doc, payload)
end

Jekyll::Hooks.register :pages, :post_convert do |doc|
  Jekyll::OgImageExtractor.extract_image(doc)
end
