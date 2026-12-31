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

  # It shows a page before a font from elsewhere has come, even from the cache, and the text of the header
  # and the footer changed size a moment later.
  def test_safari_has_the_font_before_its_first_frame
    head = ROOT.join("_includes/head.liquid").read
    font = ROOT.join("assets/js/safari-font.js").read

    assert_match(/if \(window\.CSS && CSS\.supports\("hanging-punctuation", "first"\)\) \{\s*document\.write\('<script src="[^>]*safari-font\.js/, head)
    assert_operator head.index("safari-font.js"), :<, head.index("/assets/css/tailwind.css")
    assert_includes font, 'document.fonts.add(new FontFace("Roboto Latin", font, { weight: "300 700" }));'
    assert_includes font, "SIL Open Font License"
    assert_includes ROOT.join("_sass/_typography.scss").read, 'font-family: "Roboto Latin", Roboto, sans-serif;'
  end

  # From page to page only the content fades: hiding <body> would take the header with it.
  def test_header_stays_while_pages_change
    layout_scss = ROOT.join("_sass/_layout.scss").read
    navbar_scss = ROOT.join("_sass/_navbar.scss").read
    head = ROOT.join("_includes/head.liquid").read

    refute_match(/html\.page-(loading|leaving) body/, layout_scss)
    assert_match(/^html\.page-loading,\nhtml\.page-leaving \{\n  \[role="main"\],\n  \.about-hero-inner \{\n    opacity: 0;/, layout_scss)
    assert_includes head, 'root.classList.add(fromHere || again ? "page-loading" : "page-arriving");'
    assert_includes head, '<link rel="expect" href="#footer" blocking="render">'
    # the about page's taller band is drawn up to the height of the navbar, and its content stays in place
    # (it gets shorter, as Firefox blurs its toolbar into a band that goes past the top of the page)
    assert_match(/html\.page-loading &,\n  html\.page-leaving & \{\s*height: \$navbar-height;/, navbar_scss)
    assert_includes navbar_scss, "height: calc(var(--about-hero-height) - 1px);"
  end

  # The back and forward buttons skip the fade-out, so the browser blends those pages.
  def test_pages_blend_without_a_link
    layout_scss = ROOT.join("_sass/_layout.scss").read

    assert_match(/prefers-reduced-motion: no-preference\) \{\n  @view-transition \{\n    navigation: auto;/, layout_scss)
    assert_match(/^::view-transition-old\(root\) \{\n  animation: none;/, layout_scss)
    assert_match(/^::view-transition-new\(root\) \{[^}]*animation: page-blend /m, layout_scss)
    assert_match(/^html\.page-restored \{[^}]*transition: none;/m, layout_scss)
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

  def test_pdf_viewer_is_gone_before_the_next_page_comes
    head = ROOT.join("_includes/head.liquid").read

    # Firefox shows a white page in between otherwise
    assert_match(/addEventListener\("pagehide", function \(\) \{.*?iframe\[src\*="\.pdf"\].*?empty\.removeAttribute\("src"\);\s*frame\.replaceWith\(empty\);/m, head)
    assert_match(/if \(!event\.persisted\) return;.*?iframe\[data-pdf-src\].*?frame\.setAttribute\("src", frame\.getAttribute\("data-pdf-src"\)\);/m, head)
  end

  def test_reloading_fades_out_like_changing_pages
    head = ROOT.join("_includes/head.liquid").read

    # the keys wait for the fade, except those that skip the cache
    assert_includes head, "if (event.defaultPrevented || event.shiftKey || event.altKey) return;"
    assert_match(/event\.preventDefault\(\);\s*if \(leaving\) return;[^\n]*\n\s*fadeThen\(function \(\) \{\s*window\.location\.reload\(\);/, head)
    # the button cannot, so its fade is faster; a link to another program does not start it, and it is undone if nothing comes
    assert_match(/addEventListener\("beforeunload", function \(event\) \{\s*if \(leaving \|\| still\.matches \|\| event\.timeStamp - clicked < 1000\) return;\s*root\.style\.setProperty\("--page-fade-out", "0\.1s"\);\s*fadeOut\(\);\s*setTimeout/, head)
    %w[_layout _navbar].each do |sheet|
      assert_includes ROOT.join("_sass/#{sheet}.scss").read, "transition-duration: var(--page-fade-out, 0.2s);"
    end
  end

  def test_nothing_shows_the_page_before_its_theme_and_header
    head = ROOT.join("_includes/head.liquid").read
    theme = ROOT.join("assets/js/theme.js").read

    # Firefox shows a page as soon as it has its styles, so the theme is set before them...
    set_theme = head.index('document.documentElement.setAttribute("data-theme", determineComputedTheme());')
    refute_nil set_theme
    assert_operator set_theme, :<, head.index("/assets/css/tailwind.css")
    # ...no script of ours in the head holds the page up, but the one that has Safari's font...
    head.scan(/<script[^>]*src="\{\{ '\/assets[^>]*>/).each do |tag|
      assert_match(/<script (defer|async) /, tag) unless tag.include?("safari-font.js")
    end
    assert_match(/^initTheme\(\);\n\z/, theme)
    refute_includes head, "initTheme();"
    refute_includes theme, "let determineComputedTheme"
    # ...and asking for the fonts, which lays the page out, waits for all of it
    assert_match(/whenParsed\(function \(\) \{\s*if \(document\.fonts\) document\.fonts\.ready\.then\(resolve\);/, head)
  end
end
