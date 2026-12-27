require 'test_helper'

# Pins the contact form from the server's side. The browser checks the form first,
# but spam bots skip the browser, so these rules have to hold here too
class ContactFormTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  VALID = { name: 'John', email: 'john@example.com', message: 'Hello World' }.freeze

  test "a complete message is emailed and the visitor is thanked" do
    perform_enqueued_jobs do
      assert_emails(1) { post '/contact', params: { contact: VALID } }
    end

    mail = ActionMailer::Base.deliveries.last
    assert_equal ['john@example.com'], mail.from
    assert_equal 'Contact message from: John', mail.subject
    [mail.html_part, mail.text_part].each do |part|
      assert_match 'john@example.com', part.decoded
      assert_match 'Hello World', part.decoded
    end

    assert_redirected_to '/'
    follow_redirect!
    assert_select '.flash__text', 'Your message has been sent!'

    get root_path
    assert_select '.flash__text', count: 0
  end

  test "the email is sent in the background" do
    assert_enqueued_emails(1) { post '/contact', params: { contact: VALID } }
  end

  {
    'no name' => [{ name: '' }, "can't be blank"],
    'a name that is too short' => [{ name: 'J' }, 'is too short (minimum is 2 characters)'],
    'no email' => [{ email: '' }, "can't be blank"],
    'an email that is not one' => [{ email: 'john' }, 'is invalid'],
    'no message' => [{ message: '' }, "can't be blank"],
    'a message that is too short' => [{ message: 'Hi' }, 'is too short (minimum is 5 characters)'],
    'a message that is too long' => [{ message: 'a' * 2049 }, 'is too long (maximum is 2048 characters)']
  }.each do |problem, (change, error)|
    test "#{problem} is refused with a reason and nothing is sent" do
      assert_no_enqueued_emails { post '/contact', params: { contact: VALID.merge(change) } }

      field = change.keys.first
      assert_select 'h1', /We create/
      assert_select ".field_with_errors label.message[for=contact_#{field}]", error
      assert_select '.field_with_errors label.message', count: 1
      assert_select '.flash__text', count: 0
    end
  end

  test "a refused message keeps what the visitor typed" do
    post '/contact', params: { contact: VALID.merge(email: 'john') }

    assert_select 'input[name=?][value=?]', 'contact[name]', 'John'
    assert_select 'input[name=?][value=?]', 'contact[email]', 'john'
    assert_select 'textarea[name=?]', 'contact[message]', text: 'Hello World'
  end

  test "code typed into the form is shown as text, on the page and in the email" do
    script = '<script>alert(1)</script>'

    post '/contact', params: { contact: VALID.merge(message: script, email: 'john') }
    assert_not_includes response.body, script
    assert_includes response.body, ERB::Util.html_escape(script)

    perform_enqueued_jobs { post '/contact', params: { contact: VALID.merge(message: script) } }
    html = ActionMailer::Base.deliveries.last.html_part.decoded
    assert_not_includes html, script
    assert_includes html, ERB::Util.html_escape(script)
  end

  test "a name can't add extra lines to the email's headers" do
    perform_enqueued_jobs do
      post '/contact', params: { contact: VALID.merge(name: "John\r\nBcc: someone@example.com") }
    end

    mail = ActionMailer::Base.deliveries.last
    assert_nil mail.bcc
    assert_nil Mail.new(mail.encoded).bcc
  end

  # Turned off for other tests, but on for the real site
  test "forms sent from another website are refused" do
    with_forgery_protection do
      assert_raises(ActionController::InvalidAuthenticityToken) do
        post '/contact', params: { contact: VALID }
      end

      get root_path
      token = css_select('form input[name=authenticity_token]').first['value']
      assert_enqueued_emails(1) { post '/contact', params: { contact: VALID, authenticity_token: token } }
      assert_redirected_to '/'
    end
  end

  private

  def with_forgery_protection
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    yield
  ensure
    ActionController::Base.allow_forgery_protection = original
  end
end
