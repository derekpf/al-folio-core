# frozen_string_literal: true

require_relative "test_helper"

class NavbarTest < Minitest::Test
  def test_social_and_theme_controls_share_one_nav_item
    header = ROOT.join("_includes/header.liquid").read

    assert_includes header, "{% if site.enable_navbar_social or site.enable_darkmode %}"
    assert_includes header, '<li class="navbar-social-links" role="group" aria-label="Social links and theme">'
    assert_includes header, "{% social_links %}"
    assert_includes header, '<button id="light-toggle" type="button"'
    refute_includes header, 'class="toggle-container"'
  end

  def test_shared_controls_use_section_link_spacing
    styles = ROOT.join("_sass/_navbar.scss").read

    assert_includes styles, ".navbar-social-links {"
    assert_includes styles, "gap: 1rem;"
    assert_includes styles, "padding: 0.5rem 0 calc(0.5rem - 2px);"
    assert_includes styles, "margin-left: 0;"
    assert_includes styles, "margin-right: 0;"
    assert_includes styles, "margin-left: 0.5rem;"
    # the last icon ends at the edge shared with the about page's skill tags and picture
    assert_match(/\.navbar-social-links \{\s*margin-left: 0\.5rem;\s*margin-right: 0;/, styles)
    assert_includes styles, "padding: 0;"
    # the theme toggle is as wide as its widest icon, with the icon at the right
    assert_match(/#light-toggle \{.*?width: 1em;.*?justify-content: flex-end;/m, styles)
    refute_includes styles, "transform: translateY(4px);"
  end

  def test_phone_menu_comes_down_around_its_button_like_a_curtain
    styles = ROOT.join("_sass/_navbar.scss").read
    header = ROOT.join("_includes/header.liquid").read
    script = ROOT.join("assets/js/nav-toggle.js").read
    menu = styles[/\.navbar-collapse-main \{\n      position: absolute;.*?\n    \}\n/m]

    refute_nil menu
    assert_match(/top: \$menu-gap;\s*right: \$menu-gap;\s*width: auto;/, menu)
    assert_includes menu, "border-radius: 0.25rem;"
    # the button is over the menu's first row
    assert_match(/\.navbar-toggler-main \{[^}]*position: relative;\s*z-index: 1;/, styles)
    # (not padding, which the closed menu would keep)
    assert_match(/\.navbar-menu-list \{\s*min-height: 0;\s*padding: 0 [^}]*&::before \{[^}]*height: 2\.5rem;/, styles)
    assert_includes menu, "@include frosted;"
    assert_match(/grid-template-rows: 0fr;.*&\.show \{\s*grid-template-rows: 1fr;/m, menu)
    # `.collapse` would take the closed menu away at once
    refute_includes header, 'class="collapse '
    # closed by its links, and where the links are in the bar
    assert_includes script, 'event.target.closest("a[href]:not([data-nav-dropdown-toggle])")'
    assert_includes script, 'window.matchMedia("(min-width: 576px)").addEventListener("change"'
  end

  def test_about_band_goes_up_like_a_curtain_when_the_page_scrolls
    styles = ROOT.join("_sass/_navbar.scss").read
    script = ROOT.join("assets/js/nav-toggle.js").read
    band = styles[/^\.about-hero \{.*?^\}/m]

    assert_match(/^\.navbar \{[^}]*&::before \{[^}]*@include frosted;/m, styles)
    # in place while the page is pulled past its top, over the page, and the background of the bar
    assert_match(/position: fixed;.*z-index: 1020;.*@include frosted;/m, band)
    assert_match(/&\.is-raised,\n  html\.page-loading &,\n  html\.page-leaving & \{\s*height: \$navbar-height;/, band)
    assert_match(/^\.navbar\.navbar-over-hero \{.*?&::before \{\s*display: none;/m, styles)
    # raised by a script that does not depend on the drawing's, which loads three.js
    assert_includes script, 'aboutBand.classList.toggle("is-raised", window.scrollY > 0)'
    refute_includes styles, "animation-timeline"
  end

  def test_progress_line_stays_with_the_bar
    styles = ROOT.join("_sass/_navbar.scss").read
    script = ROOT.join("assets/js/progress-bar.js").read

    assert_match(/^\.about-hero:not\(\.is-raised\) ~ progress \{\s*opacity: 0;/, styles)
    assert_includes script, "progressBar.style.top = `${navbarHeight}px`;"
    refute_includes script, 'getElementById("about-hero")'
  end

  def test_phones_do_not_pull_the_page_past_its_top
    layout = ROOT.join("_sass/_layout.scss").read

    assert_match(/@media \(hover: none\) and \(pointer: coarse\) \{\s*overscroll-behavior-y: none;/, layout)
  end
end
