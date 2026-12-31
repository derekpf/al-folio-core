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
    assert_includes styles, "padding: 0.5rem 0;"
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

  def test_phone_menu_hangs_from_the_bar_like_a_curtain
    styles = ROOT.join("_sass/_navbar.scss").read
    header = ROOT.join("_includes/header.liquid").read
    script = ROOT.join("assets/js/nav-toggle.js").read
    menu = styles[/\.navbar-collapse-main \{\n      position: absolute;.*?\n    \}\n/m]

    refute_nil menu
    assert_match(/right: \$page-inset;\s*width: auto;/, menu)
    assert_includes menu, "@include frosted;"
    assert_match(/grid-template-rows: 0fr;.*&\.show \{\s*grid-template-rows: 1fr;/m, menu)
    # `.collapse` would take the closed menu away at once
    refute_includes header, 'class="collapse '
    # closed by its links, and where the links are in the bar
    assert_includes script, 'event.target.closest("a[href]:not([data-nav-dropdown-toggle])")'
    assert_includes script, 'window.matchMedia("(min-width: 576px)").addEventListener("change"'
  end

  def test_bar_is_frosted_as_soon_as_the_about_page_scrolls
    styles = ROOT.join("_sass/_navbar.scss").read
    script = ROOT.join("assets/js/hand-cube.js").read

    # on a layer of its own, or the menu in the bar could not blur what is behind it
    assert_match(/^\.navbar \{[^}]*&::before \{[^}]*@include frosted;/m, styles)
    assert_match(/&:not\(\.is-scrolled\) \{[^}]*&::before \{\s*opacity: 0;/m, styles)
    assert_match(/&\.is-scrolled:not\(\.is-past-hero\)::before \{\s*background-color: \$header-bg-strong;/, styles)
    assert_includes script, "const scrolled = window.scrollY > 0;"
    assert_includes script, 'nav.classList.toggle("is-scrolled", scrolled);'
    # Safari draws the scroll-driven band in the wrong place
    assert_includes styles, "@supports (animation-timeline: scroll()) and (not (hanging-punctuation: first)) {"
    assert_includes script, 'hero.classList.toggle("is-pinned", !scrolled);'
  end
end
