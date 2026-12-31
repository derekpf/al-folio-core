# frozen_string_literal: true

require_relative "test_helper"

# Every page in the projects collection gets a divider under its title and a closing divider with a
# link back to the projects page, from the page layout itself rather than per-project front matter.
class ProjectPageTest < Minitest::Test
  def test_page_layout_adds_project_chrome_for_the_projects_collection
    layout = ROOT.join("_layouts/page.liquid").read

    assert_includes layout, "{% if page.collection == 'projects' %}"
    assert_includes layout, '<div class="post{% if is_project_page %} project-page{% endif %}">'
    assert_match(
      %r{<footer class="project-footer">\s*<a class="project-back-link" href="\{\{ '/projects/' \| relative_url \}\}">\s*<i class="fa-solid fa-arrow-left" aria-hidden="true"></i> back to projects\s*</a>\s*</footer>},
      layout
    )
    # the footer comes after the page body
    assert_operator layout.index("{{ content }}"), :<, layout.index('<footer class="project-footer">')
  end

  def test_project_dividers_use_the_site_divider
    styles = ROOT.join("_sass/_blog.scss").read

    assert_match(/\.project-page \{\s*\.post-header \{\s*border-bottom: 1px solid var\(--global-divider-color\);/, styles)
    assert_match(/\.project-footer \{\s*border-top: 1px solid var\(--global-divider-color\);/, styles)
  end

  def test_project_captions_get_the_space_of_a_figure_below
    styles = ROOT.join("_sass/_blog.scss").read

    assert_match(/\.project-page \{.*?\.caption \{\s*margin-bottom: calc\(2rem - 0\.3rem\);\s*[^}]*&:has\(\+ \.row\) \{\s*margin-bottom: 0;/m, styles)
    refute_includes styles, "article .row:has(figure)"
  end

  def test_project_keywords_sit_below_the_title_as_pills
    layout = ROOT.join("_layouts/page.liquid").read
    navbar = ROOT.join("_sass/_navbar.scss").read
    blog = ROOT.join("_sass/_blog.scss").read
    metadata = ROOT.join("_includes/metadata.liquid").read

    assert_match(
      %r{<div class="project-title-row">\s*<h1 class="post-title">\{\{ page.title \}\}</h1>\s*\{% if page.keywords and page.keywords.size > 0 %\}\s*<ul class="project-keywords" aria-label="Keywords">\s*\{% for keyword in page.keywords %\}\s*<li class="project-keyword">\{\{ keyword \}\}</li>},
      layout
    )
    # the same pill style as the about page's skill tags
    assert_match(/\.hero-skill,\s*\.project-keyword \{\s*padding: 0\.2rem 0\.7rem;/, navbar)
    # the pills sit in their own row below the title, left-aligned and wrapping across the full width
    assert_match(/\.project-keywords \{\s*display: flex;\s*flex-wrap: wrap;\s*justify-content: flex-start;/, blog)
    refute_match(/calc\(\d+% - 0\.75rem\)/, blog)
    # a keyword list becomes a comma-separated meta tag
    assert_includes metadata, "{{ page.keywords | join: ', ' }}"
  end
end
