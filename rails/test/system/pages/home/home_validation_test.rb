require 'application_system_test_case'

class HomeValidationTest < ApplicationSystemTestCase
  test "points out a bad email before the form is sent" do
    visit root_url

    fill_in "Email", with: "john"
    find_field("Email").send_keys(:tab)

    assert_selector ".message", text: "is invalid"
  end

  test "thank you message goes away by itself" do
    visit root_url

    fill_in "Name", with: "John"
    fill_in "Email", with: "john@example.com"
    fill_in "Message", with: "Hello World"
    click_button("Contact")

    assert_selector ".flash__text", text: "Your message has been sent!"
    assert_no_selector ".flash__text", wait: 15
  end
end
