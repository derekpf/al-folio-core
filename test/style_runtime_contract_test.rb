# frozen_string_literal: true

require_relative "test_helper"

class StyleRuntimeContractTest < Minitest::Test
  def test_utilities_scss_avoids_transition_all
    utilities_scss = ROOT.join("_sass/_utilities.scss").read
    refute_match(/transition\s*:\s*all\s+/i, utilities_scss)
  end

  def test_page_margins_reserve_a_stable_scrollbar_gutter
    layout_scss = ROOT.join("_sass/_layout.scss").read

    assert_includes layout_scss, "html {\n  scrollbar-gutter: stable;\n}"
  end

  # The hazes are drawn behind <body>, so a background on <body> (Tailwind's base layer sets one)
  # would hide them.
  def test_background_hazes_show_through_the_body
    layout_scss = ROOT.join("_sass/_layout.scss").read
    themes_scss = ROOT.join("_sass/_themes.scss").read

    assert_match(/^html::before \{[^}]*position: fixed;[^}]*z-index: -1;/m, layout_scss)
    assert_match(/^body \{[^}]*background-color: transparent;/m, layout_scss)
    %w[color strength].each do |setting|
      assert_equal 1, themes_scss.scan(/--global-haze-#{setting}:/).length, "light and dark mode share one haze #{setting}"
    end
  end

  def test_tailwind_entry_contract
    tailwind_app_css = ROOT.join("assets/tailwind/app.css").read

    assert_match(/@config\s+"..\/..\/tailwind\.config\.js";/, tailwind_app_css)
    assert_match(/@import\s+"tailwindcss\/theme\.css"\s+layer\(theme\);/, tailwind_app_css)
    assert_match(/@import\s+"tailwindcss\/utilities\.css"\s+layer\(utilities\);/, tailwind_app_css)
    refute_match(/@tailwind\s+base;|@tailwind\s+components;|@tailwind\s+utilities;/, tailwind_app_css)
  end

  def test_repository_template_class_contract
    repository_include = ROOT.join("_includes/repository/repo.liquid").read
    repository_user_include = ROOT.join("_includes/repository/repo_user.liquid").read

    assert_includes repository_include, 'class="repo p-2 text-center"'
    assert_includes repository_user_include, 'class="repo p-2 text-center"'
  end
end
