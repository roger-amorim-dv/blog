# frozen_string_literal: true

require 'tmpdir'
require_relative '../blog'

def check(condition, message)
  raise message unless condition
end

def expect_failure(message)
  yield
  raise message
rescue ArgumentError
  true
end

source = File.expand_path('..', __dir__)
Dir.mktmpdir do |folder|
  Dir.chdir(folder) do
    FileUtils.cp_r(%w[templates assets examples].map { |dir| File.join(source, dir) }, '.')
    FileUtils.mkdir_p('posts')
    ENV.delete('SITE_URL')
    ENV['CF_PAGES'] = '1'
    ENV['CF_PAGES_URL'] = 'https://123abc.notes.pages.dev'
    blog = Blog.new
    check(blog.origin == 'https://notes.pages.dev', 'Temporary deployment URL in canonical links')
    blog.build
    check(!File.exist?('dist/retry-budgets'), 'An example was deployed')
    Blog::LANGUAGES.each_key do |lang|
      base = "dist#{blog.url('/', lang)}"
      categories = blog.strings_for(lang).fetch('categories')
      check(categories.keys == %w[cloud architecture security devops sre ai investing], "Missing topics in #{lang}")
      homepage = File.read(base + 'index.html', encoding: 'UTF-8')
      check(homepage.scan(%r{<option>(.*?)</option>}).flatten == categories.values, "Empty site filter missing topics in #{lang}")
      check(blog.strings_for(lang).keys.sort == blog.strings_for('en').keys.sort, "Incomplete #{lang} translations")
      %w[index.html about/index.html 404.html].each do |path|
        html = File.read(base + path, encoding: 'UTF-8')
        check(html.include?(%(<html lang="#{lang}">)), "Wrong language in #{base + path}")
      end
      check(File.read(base + 'feed.xml').include?("<language>#{lang}</language>"), "Wrong feed language for #{lang}")
    end
    Blog.new(preview: true).build
    check(File.read('.preview/index.html').include?('href="retry-budgets/index.html"'), 'Example missing from preview')
    preview = File.read('.preview/pt-br/retry-budgets/index.html', encoding: 'UTF-8')
    check(preview.include?('22 de dez de 2026'), 'Expected localized article date')
    check(preview.include?('href="../../es/retry-budgets/index.html"'), 'Language switch lost the article')
    pt_home = File.read('.preview/pt-br/index.html', encoding: 'UTF-8')
    check(pt_home.include?('data-topic="Investimento-anjo"'), 'Missing translated topic on example')
    check(pt_home.scan('<option>').size == 7, 'Duplicate topics in preview')

    blog.new_draft('a-test')
    blog.build
    check(!File.exist?('dist/a-test'), 'Draft was deployed')
    Blog.new(preview: true).build
    check(File.exist?('.preview/a-test/index.html'), 'Missing draft')
    check(!File.exist?('.preview/retry-budgets'), 'Preview mixed examples with drafts')

    FileUtils.mv('drafts/a-test.md', 'posts/a-test.md')
    File.write('posts/a-test.md', <<~MARKDOWN)
      ---
      title: "SRE & engenharia — produção"
      date: "2026-12-26"
      topic: SRE
      summary: "A < B"
      ---
      ## Try it

      This is **important**. Ação e reação.

      ```sh
      echo "one" > file
      ```
    MARKDOWN
    FileUtils.cp('examples/cost-per-job.md', 'posts/cost-per-job.md')
    ENV['SITE_URL'] = 'https://blog.example.com/'
    Blog.new.build
    home = File.read('dist/index.html')
    check(home.index('href="/a-test/"') < home.index('href="/cost-per-job/"'), 'Sort order is wrong')
    es_home = File.read('dist/es/index.html', encoding: 'UTF-8')
    check(es_home.include?('data-topic="Ingeniería en la nube"'), 'Fallback article should match the Spanish filter')
    page = File.read('dist/a-test/index.html', encoding: 'UTF-8')
    check(page.include?('<strong>important</strong>') && page.include?('&gt; file'), 'Markdown rendering failed')
    check(page.include?('Ação e reação.'), 'UTF-8 Markdown was corrupted')
    %w[index.html a-test/index.html feed.xml].each do |path|
      content = File.read("dist/#{path}", encoding: 'UTF-8')
      check(content.valid_encoding? && content.include?('SRE &amp; engenharia — produção'), "Invalid UTF-8 or escaping in #{path}")
    end
    %w[a-test/index.html feed.xml sitemap.xml].each do |path|
      check(File.read("dist/#{path}").include?('https://blog.example.com/a-test/'), "Incorrect URL in #{path}")
    end

    blog.new_draft('a-test', 'pt-br')
    FileUtils.mkdir_p('posts/pt-br')
    FileUtils.mv('drafts/pt-br/a-test.md', 'posts/pt-br/')
    Blog.new.build
    pt_feed = File.read('dist/pt-br/feed.xml', encoding: 'UTF-8')
    check(pt_feed.include?('https://blog.example.com/pt-br/a-test/'), 'Missing translated article')
    check(!pt_feed.include?('cost-per-job'), 'Untranslated article in Portuguese feed')
    es_page = File.read('dist/es/a-test/index.html', encoding: 'UTF-8')
    check(es_page.include?('Idioma del artículo · English'), 'Missing fallback language label')
    check(es_page.include?('rel="canonical" href="https://blog.example.com/a-test/"'), 'Incorrect fallback canonical')
    FileUtils.rm('posts/pt-br/a-test.md')
    FileUtils.rm('posts/a-test.md')
    Blog.new.build
    check(!File.exist?('dist/a-test'), 'Removed article was retained')
    %w[about assets en pt-br es ../unsafe Bad_Name].each do |slug|
      expect_failure("Accepted #{slug}") { blog.validate_slug(slug) }
    end
  end
end
puts 'Publishing checks passed.'
