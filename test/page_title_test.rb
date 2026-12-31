# frozen_string_literal: true

require_relative "test_helper"

class PageTitleTest < Minitest::Test
  def test_non_home_pages_are_marked_for_shared_title_styling
    default_layout = ROOT.join("_layouts/default.liquid").read
    distill_layout = ROOT.join("_layouts/distill.liquid").read
    styles = ROOT.join("_sass/_blog.scss").read

    assert_includes default_layout, "{% unless page.layout == 'about' %}non-home-page {% endunless %}"
    assert_includes distill_layout, "{% unless page.layout == 'about' %}non-home-page {% endunless %}"
    assert_includes distill_layout, '<h1 class="post-title">{{ page.title }}</h1>'
    assert_includes styles, "body.non-home-page .post-title {\n  font-weight: 400;\n  text-transform: capitalize;\n}"
  end

  def test_tab_shows_the_site_and_the_page_with_a_dot_between
    metadata = ROOT.join("_includes/metadata.liquid").read

    assert_includes metadata, "<title>{{ title | strip }}{% if tab_title != '' %} · {{ tab_title }}{% endif %}</title>"
    # the home page only has the name
    assert_includes metadata, "{% if page.url != '/' and page.title != 'blank' %}"
  end
end
