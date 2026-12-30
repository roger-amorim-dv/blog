# frozen_string_literal: true

require 'cgi'
require 'date'
require 'erb'
require 'fileutils'
require 'rdoc'
require 'rdoc/markdown'
require 'rdoc/markup/to_html'
require 'time'
require 'yaml'

class Blog
  AUTHOR = 'Roger Amorim'
  GITHUB = 'https://github.com/roger-amorim-dv'
  LINKEDIN = 'https://www.linkedin.com/in/roger-amorim-6a932a153/'
  LANGUAGES = { 'en' => 'English', 'pt-BR' => 'Português do Brasil', 'es' => 'Español' }.freeze
  ART = %w[wave cubes orbit stairs].freeze
  RESERVED = %w[about assets index 404 en pt-br es].freeze

  def initialize(preview: false)
    @preview = preview
    @output = preview ? '.preview' : 'dist'
    # A Pages deployment URL can have a temporary subdomain before the project name.
    pages = ENV.fetch('CF_PAGES_URL', '').sub(%r{\Ahttps://[^./]+\.([^.]+\.pages\.dev)/?\z}, 'https://\1')
    @origin = ENV.fetch('SITE_URL', pages).delete_suffix('/')
    @origin = 'http://localhost:8000' if @origin.empty? && !ENV['CF_PAGES']
    abort 'Set SITE_URL to your public HTTPS origin, without a path.' unless
      @origin.match?(%r{\Ahttps://[a-z0-9.-]+\z}i) || (@origin == 'http://localhost:8000' && !ENV['CF_PAGES'])
  end

  def h(value)
    CGI.escapeHTML(value.to_s)
  end

  def validate_slug(slug)
    raise ArgumentError, "Invalid or reserved slug #{slug.inspect}. Use a name like retry-budgets." unless
      slug&.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/) && !RESERVED.include?(slug)
  end

  def new_draft(slug, language = 'en')
    validate_slug(slug)
    locale = LANGUAGES.keys.find { |lang| lang.casecmp?(language) }
    abort 'Choose en, pt-br or es.' unless locale
    filename = url("/#{slug}.md", locale)
    abort 'That article already exists.' if File.exist?("posts#{filename}")
    path = "drafts#{filename}"
    FileUtils.mkdir_p(File.dirname(path))
    strings = strings_for(locale)
    draft = strings.fetch('draft')
    File.open(path, 'wx') do |file|
      file.puts <<~MARKDOWN
        ---
        title: "#{slug.tr('-', ' ').capitalize}"
        date: "#{Date.today.iso8601}"
        topic: "#{strings.fetch('categories').fetch('cloud')}"
        summary: "#{draft.fetch('summary')}"
        ---

        #{draft.fetch('body')}
      MARKDOWN
    end
    puts "Created #{path}. Run ruby blog.rb preview to read it locally."
  end

  def read_post(path)
    slug = File.basename(path, '.md')
    validate_slug(slug)
    match = File.read(path, encoding: 'UTF-8').gsub("\r\n", "\n").match(/\A---\n(.+?)\n---\n(.+)\z/m)
    abort "#{path} needs a metadata block followed by Markdown." unless match && !match[2].strip.empty?
    data = YAML.safe_load(match[1], permitted_classes: [Date])
    %w[title topic summary].each do |key|
      abort "#{path} needs a #{key}." unless data.is_a?(Hash) && data[key].is_a?(String) && !data[key].strip.empty?
    end
    date = Date.iso8601(data['date'].to_s)
    abort "#{path} needs a YYYY-MM-DD date." unless date.iso8601 == data['date'].to_s
    art = data.fetch('art', ART[slug.bytes.sum % ART.size])
    abort "Choose art from #{ART.join(', ')} in #{path}." unless ART.include?(art)
    options = RDoc::Options.new
    options.pipe = true
    html = RDoc::Markdown.parse(match[2]).accept(RDoc::Markup::ToHtml.new(options))
    { title: data['title'], topic: data['topic'], summary: data['summary'], date: date,
      path: "/#{slug}/", art: art, body: html, minutes: (match[2].split.size / 220.0).ceil }
  rescue ArgumentError, Psych::Exception => e
    abort "#{path} — #{e.message}"
  end

  def url(path, lang = @lang)
    lang == 'en' ? path : "/#{lang.downcase}#{path}"
  end

  def strings_for(lang)
    @locales ||= {}
    @locales[lang] ||= YAML.safe_load(File.read("templates/locales/#{lang.downcase}.yml", encoding: 'UTF-8'))
  end

  def localized_topic(topic)
    @category_keys ||= LANGUAGES.keys.each_with_object({}) do |lang, keys|
      strings_for(lang).fetch('categories').each { |key, label| keys[label.downcase] = key }
    end
    @strings.fetch('categories').fetch(@category_keys[topic.strip.downcase], topic.strip)
  end

  def format_date(date)
    format(@strings.fetch('date'), day: date.day, month: @strings.fetch('months')[date.month - 1], year: date.year)
  end

  def render(name, locals = {})
    template = File.read("templates/#{name}.erb", encoding: 'UTF-8')
    ERB.new(template, trim_mode: '-').result_with_hash(locals.merge(site: self, t: @strings, lang: @lang))
  end

  attr_reader :origin

  def page(path, title, description, body, translations = LANGUAGES.keys)
    canonical = url(path, translations.include?(@lang) ? @lang : translations.first)
    html = render('layout', path: path, title: title, description: description, body: body,
                  canonical: canonical, translations: translations)
    output = url(path.end_with?('/') ? "#{path}index.html" : path)
    if @preview
      # File URLs work even without a local HTTP server.
      prefix = '../' * (output.count('/') - 1)
      html = html.gsub(%r{(href|src)="/(?!/)([^"]*)"}) do
        attr, target = Regexp.last_match.captures
        target += 'index.html' if target.empty? || target.end_with?('/')
        %(#{attr}="#{prefix}#{target}")
      end
    end
    FileUtils.mkdir_p(File.dirname(@output + output))
    File.write(@output + output, html)
  end

  def collect_posts(directories)
    groups = {}
    directories.each do |dir|
      LANGUAGES.each_key do |lang|
        Dir["#{dir}#{url('/*.md', lang)}"].each do |file|
          post = read_post(file)
          versions = groups[post[:path]] ||= {}
          abort "Duplicate article #{file}" if versions.key?(lang)
          versions[lang] = post.merge(lang: lang)
        end
      end
    end
    groups
  end

  def build_language(lang, groups)
    @lang = lang
    @strings = strings_for(lang)
    posts = groups.values.map do |versions|
      # Keep the archive complete even when a translation hasn't been written yet.
      available = LANGUAGES.keys & versions.keys
      post = versions[lang] || versions.fetch(available.first)
      post.merge(translations: available, topic: localized_topic(post[:topic]))
    end.sort_by { |p| [p[:date], p[:path]] }.reverse

    FileUtils.mkdir_p(@output + url('/'))
    topics = @strings.fetch('categories').values | posts.map { |post| post[:topic] }.sort
    page('/', "#{@strings.fetch('title')} — #{AUTHOR}", @strings.fetch('description'), render('index', posts: posts, topics: topics))
    page('/about/', @strings.fetch('profile'), @strings.fetch('bio'), render('about'))
    page('/404.html', @strings.fetch('missing'), '', render('404'))
    posts.each_with_index do |post, i|
      page(post[:path], "#{post[:title]} — #{AUTHOR}", post[:summary],
           render('article', post: post, older: posts[i + 1]), post[:translations])
    end
    translated = posts.select { |post| post[:lang] == lang }
    File.write(@output + url('/feed.xml'), render('feed', posts: translated.first(30)))
    (['/', '/about/'] + translated.map { |post| post[:path] }).map { |path| url(path) }
  end

  def build
    groups = collect_posts(@preview ? %w[posts drafts] : %w[posts])
    groups = collect_posts(%w[examples]) if @preview && groups.empty?
    FileUtils.rm_rf(@output)
    FileUtils.mkdir_p(@output)
    FileUtils.cp_r('assets', @output)
    urls = LANGUAGES.keys.flat_map { |lang| build_language(lang, groups) }
    File.write("#{@output}/sitemap.xml", %(<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n) +
      urls.map { |url| "<url><loc>#{@origin}#{url}</loc></url>\n" }.join + "</urlset>\n")
    File.write("#{@output}/robots.txt", "User-agent: *\nAllow: /\nSitemap: #{@origin}/sitemap.xml\n")
    puts "Built #{groups.size} articles in #{LANGUAGES.size} languages under #{@output}/"
  end
end

if __FILE__ == $PROGRAM_NAME
  Dir.chdir(__dir__)
  begin
    case ARGV[0]
    when 'new' then Blog.new.new_draft(ARGV[1], ARGV[2] || 'en')
    when 'preview' then Blog.new(preview: true).build
    when 'build', nil then Blog.new.build
    else abort 'Usage: ruby blog.rb [new SLUG [en|pt-br|es] | preview | build]'
    end
  rescue ArgumentError, Errno::EEXIST => e
    abort e.message
  end
end
