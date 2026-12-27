require 'application_system_test_case'

class HomeValidationTest < ApplicationSystemTestCase
  test "points out a bad email before the form is sent" do
    visit root_url

    fill_in "Email", with: "john"
    find_field("Email").send_keys(:tab)

    assert_selector ".message", text: "is invalid"
  end

  test "thank you message flies away with its balloon in one piece" do
    visit root_url

    fill_in "Name", with: "John"
    fill_in "Email", with: "john@example.com"
    fill_in "Message", with: "Hello World"
    click_button("Contact")

    assert_selector ".flash__text", text: "Your message has been sent!"
    resting = balloon
    sleep 7
    flying = balloon

    assert_operator flying["top"], :<, resting["top"]
    assert_in_delta resting["height"], flying["height"], 1
    assert_equal %w[visible visible], flying["overflow"]
    assert_no_selector ".flash__text", wait: 10
  end

  private

  def balloon
    evaluate_script(<<~JS)
      (function () {
        var box = document.querySelector(".flash__icon svg").getBoundingClientRect();
        var overflow = [".flash__message", ".flash__icon"].map(function (name) {
          return getComputedStyle(document.querySelector(name)).overflow;
        });
        return { top: box.top, height: box.height, overflow: overflow };
      })()
    JS
  end
end
