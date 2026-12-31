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

  def test_phone_menu_comes_down_out_of_the_header_like_a_curtain
    styles = ROOT.join("_sass/_navbar.scss").read
    header = ROOT.join("_includes/header.liquid").read
    script = ROOT.join("assets/js/nav-toggle.js").read
    menu = styles[/\.navbar-collapse-main \{\n      position: absolute;.*?\n    \}\n/m]

    refute_nil menu
    # part of the header: at the window's edge, from the line under the bar, which is its lower edge
    assert_match(/top: \$navbar-height - 1px;\s*right: 0;\s*width: auto;\s*height: calc\(1px \+ var\(--menu-drop\) \* var\(--menu-height, 0px\)\);/, menu)
    # one layer behind the bar and the menu, for one blur
    refute_includes menu, "frosted"
    assert_match(/^  header\.menu-drawn \.navbar::before \{\s*display: block;\s*bottom: calc\(-1px - var\(--menu-drop\) \* var\(--menu-height\)\);.*?-webkit-mask: \$mask;\s*mask: \$mask;/m, styles)
    assert_match(/@property --menu-drop \{\s*syntax: "<number>";\s*inherits: true;/, styles)
    # the first link is in the bar, beside the button
    assert_match(/> :first-child \{\s*position: absolute;\s*top: calc\(#\{\$menu-icon-middle - \$navbar-height \+ 1px\} - #\{\$menu-row\} \/ 2\);/, styles)
    # and the links are in line at the left, that one too
    links = styles[/^    \.navbar-menu-list \{\n.*?^    \}\n/m]
    assert_includes links, "\n      text-align: left;"
    assert_match(/> :first-child \{.*?\n        left: \$page-inset;/m, links)
    # the about page's band goes up before the menu comes down, and comes back after it
    assert_match(/setMenu\(true\);\s*drawBand\(\);\s*if \(aboutBand\) await settled\(aboutBand\);.*?classList\.add\("menu-drawn", "menu-down"\);/m, script)
    assert_match(/await settled\(header\);\s*if \(menuOpen\) return;\s*header\.classList\.remove\("menu-drawn"\);\s*drawBand\(\);/, script)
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
    assert_includes script, 'classList.toggle("is-raised", menuOpen || window.scrollY > 0)'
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
