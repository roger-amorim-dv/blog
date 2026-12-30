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
  PORTRAIT = "#{GITHUB}.png?size=512"
  DESCRIPTION = 'Weekly notes on cloud engineering, DevOps, SRE, applied AI, and venture capital.'
  BIO = 'Roger Amorim is a Senior Cloud Engineer at Clutch, a former founder and CTO, and a volunteer AWS mentor based in São Paulo, Brazil.'
  ART = %w[wave cubes orbit stairs].freeze
  RESERVED = %w[about assets index 404].freeze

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

  def new_draft(slug)
    validate_slug(slug)
    abort 'That article already exists.' if File.exist?("posts/#{slug}.md")
    FileUtils.mkdir_p('drafts')
    path = "drafts/#{slug}.md"
    File.open(path, 'wx') do |file|
      file.puts <<~MARKDOWN
        ---
        title: "#{slug.tr('-', ' ').capitalize}"
        date: "#{Date.today.iso8601}"
        topic: "Engineering"
        summary: "A short description for the article list and RSS feed."
        ---

        Write your opening paragraph here.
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

  def render(name, locals = {})
    template = File.read("templates/#{name}.erb", encoding: 'UTF-8')
    ERB.new(template, trim_mode: '-').result_with_hash(locals.merge(site: self))
  end

  attr_reader :origin

  def page(path, title, description, body)
    html = render('layout', path: path, title: title, description: description, body: body)
    output = path.end_with?('/') ? "#{path}index.html" : path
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

  def build
    files = Dir['posts/*.md']
    if @preview
      files += Dir['drafts/*.md']
      files = Dir['examples/*.md'] if files.empty?
    end
    posts = files.map { |file| read_post(file) }.sort_by { |p| [p[:date], p[:path]] }.reverse
    abort 'A draft and post have the same slug.' unless posts.map { |p| p[:path] }.uniq.size == posts.size
    FileUtils.rm_rf(@output)
    FileUtils.mkdir_p(@output)
    FileUtils.cp_r('assets', @output)
    page('/', "Field Notes — #{AUTHOR}", DESCRIPTION, render('index', posts: posts))
    page('/about/', "About #{AUTHOR}", BIO, render('about'))
    page('/404.html', 'Page not found', '', '<section class="narrow"><h1>Page not found.</h1><a href="/">Browse all articles →</a></section>')
    posts.each_with_index do |post, i|
      page(post[:path], "#{post[:title]} — #{AUTHOR}", post[:summary], render('article', post: post, older: posts[i + 1]))
    end
    File.write("#{@output}/feed.xml", render('feed', posts: posts.first(30)))
    urls = ['/', '/about/'] + posts.map { |p| p[:path] }
    File.write("#{@output}/sitemap.xml", %(<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n) +
      urls.map { |url| "<url><loc>#{@origin}#{url}</loc></url>\n" }.join + "</urlset>\n")
    File.write("#{@output}/robots.txt", "User-agent: *\nAllow: /\nSitemap: #{@origin}/sitemap.xml\n")
    puts "Built #{posts.size} articles in #{@output}/index.html"
  end
end

if __FILE__ == $PROGRAM_NAME
  Dir.chdir(__dir__)
  begin
    case ARGV[0]
    when 'new' then Blog.new.new_draft(ARGV[1])
    when 'preview' then Blog.new(preview: true).build
    when 'build', nil then Blog.new.build
    else abort 'Usage: ruby blog.rb [new SLUG | preview | build]'
    end
  rescue ArgumentError, Errno::EEXIST => e
    abort e.message
  end
end
