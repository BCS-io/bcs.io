require 'test_helper'

# Pins what a visitor gets from every public page, so an upgrade can't quietly change it
class PagesTest < ActionDispatch::IntegrationTest
  PAGES = {
    '/' => 'We create successful digital products',
    '/about' => 'About',
    '/work' => 'Work',
    '/works/lettings' => 'Lettings',
    '/works/schedule_gardener' => 'Schedule Gardener'
  }.freeze

  PAGES.each do |path, heading|
    test "#{path} shows its heading, menu and footer" do
      get path

      assert_response :success
      assert_select 'h1', /#{heading}/
      assert_select 'header nav li', count: 3
      assert_select 'header nav a[href=?]', '/#contact-us', text: 'Contact'
      assert_select 'footer a[href=?]', 'mailto:hello@bcs.io'
      assert_select '.footer__copyright', /BCS Ltd. All rights reserved/
    end

    test "#{path} has every picture, style and script it asks for" do
      get path

      # inline_svg leaves this in the page, rather than failing, when a file is missing
      assert_no_match(/SVG file not found/i, response.body)
      assert_select 'svg'

      local_files.each do |file|
        get file
        assert_equal 200, response.status, "#{path} asks for #{file}"
      end
    end
  end

  test "pages load the site's stylesheet and script" do
    get root_path

    styles = css_select('link[rel=stylesheet]').map { |tag| tag['href'] }
    scripts = css_select('script[src]').map { |tag| tag['src'] }

    assert_includes styles.map { |file| fetch(file) }.join, '.c-btn--action'
    assert_includes scripts.map { |file| fetch(file) }.join, 'turbolinks:load'
  end

  test "titles" do
    { '/' => 'BCS.io', '/about' => 'About | BCS.io', '/work' => 'Work | BCS.io' }.each do |path, title|
      get path
      assert_select 'title', title
    end
  end

  test "work links to each project" do
    get work_pages_path

    assert_select 'figure a[href=?]', '/works/lettings'
    assert_select 'figure a[href=?]', '/works/schedule_gardener'
    assert_select 'figure a[href=?]', 'https://github.com/BCS-io/bcs.io'
  end

  test "project pages have a trail back to home and work" do
    { '/works/lettings' => 'Lettings', '/works/schedule_gardener' => 'Schedule Gardener' }.each do |path, name|
      get path

      assert_select 'nav ol li', count: 3
      assert_select 'nav ol li a[href=?]', '/', text: 'Home'
      assert_select 'nav ol li a[href=?]', '/work', text: 'Work'
      assert_select 'nav ol li:last-child span', text: name
      assert_select 'nav ol li:last-child a', count: 0
    end
  end

  test "project pages show their screenshots" do
    { '/works/lettings' => 2, '/works/schedule_gardener' => 2 }.each do |path, count|
      get path
      assert_select 'img[src]', count: count
    end
  end

  # Dokku asks for this after a deploy, and keeps the old version if the answer is wrong
  test "deploy health check" do
    get '/check.txt'

    assert_response :success
    assert_equal 'simple_check', response.body
  end

  test "unknown pages are not found" do
    assert_raises(ActionController::RoutingError) { get '/no-such-page' }
  end

  private

  def fetch(file)
    get file
    response.body
  end

  def local_files
    css_select('img[src], script[src], link[href]')
      .map { |tag| tag['src'] || tag['href'] }
      .select { |url| url.start_with?('/') && !url.start_with?('//') }
      .uniq
  end
end
