# frozen_string_literal: true
require 'digest/md5'

module Jekyll
  module LocalCacheBust
    def bust_sass_cache(input)
      site = @context.registers[:site]
      sass_dir = File.join(site.source, site.config.dig('sass', 'sass_dir') || '_sass')
      files = Dir.glob(File.join(sass_dir, '**', '*')).select { |f| File.file?(f) }

      entry_file = File.join(site.source, input.sub(%r{\A/}, '').sub(/\.css\z/, '.scss'))
      files << entry_file if File.file?(entry_file)

      content = files.sort.map { |f| File.binread(f) }.join
      "#{input}?v=#{Digest::MD5.hexdigest(content)}"
    end
  end
end

Liquid::Template.register_filter(Jekyll::LocalCacheBust)

