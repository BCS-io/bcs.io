require 'test_helper'

class FooterTest < ActionDispatch::IntegrationTest
  test "copyright shows the current year and rolls over at new year" do
    travel_to Time.zone.local(2030, 12, 31, 23, 59, 59) do
      get root_path
      assert_select '.footer__copyright', /© 2030 BCS Ltd/
    end

    travel_to Time.zone.local(2031, 1, 1) do
      get root_path
      assert_select '.footer__copyright', /© 2031 BCS Ltd/
    end
  end
end
