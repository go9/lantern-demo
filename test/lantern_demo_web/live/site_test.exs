defmodule LanternDemoWeb.SiteTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias LanternDemoWeb.Site.Catalog

  @endpoint LanternDemoWeb.Endpoint

  defp page(path), do: build_conn() |> get(path) |> html_response(200)

  # Rubric item A9. A component on the site has examples that run, their code and its attributes.
  test "every component has three examples, their code, its attributes and one marked entry" do
    for component <- Catalog.all() do
      document = component.path |> page() |> LazyHTML.from_document()
      count = fn selector -> document |> LazyHTML.query(selector) |> Enum.count() end
      examples = component.examples.examples()

      assert length(examples) >= 3, component.name

      for %{name: name, source: source} <- examples do
        shown = document |> LazyHTML.query("#code-#{name}") |> LazyHTML.text()
        assert shown == source, "#{component.name} #{name}"
        assert source == LanternDemoWeb.Site.Example.format(source), "#{component.name} #{name}"

        if name in component.examples.framed() do
          [src] =
            document |> LazyHTML.query("#example-#{name} iframe") |> LazyHTML.attribute("src")

          assert src |> page() |> LazyHTML.from_document() |> LazyHTML.query(".framed *") |> Enum.any?()
        else
          assert count.("#example-#{name} .stage *") > 0, "#{component.name} #{name}"
        end
      end

      ids = document |> LazyHTML.query("[id]") |> LazyHTML.attribute("id")
      assert ids -- Enum.uniq(ids) == [], component.name

      names = document |> LazyHTML.query("#attributes td:first-child") |> LazyHTML.text()
      assert Catalog.functions(component) != [], component.name

      for {_, spec} <- Catalog.functions(component),
          attr <- spec.attrs,
          do: assert(names =~ to_string(attr.name), component.name)

      marked = LazyHTML.query(document, "#site-sidebar a[aria-current=page]")
      assert LazyHTML.attribute(marked, "href") == [component.path]
    end
  end

  test "everyday words find the component" do
    first = fn query -> hd(Catalog.search(query)).name end
    assert first.("combobox") == "Autocomplete"
    assert "Sheet" in Enum.map(Enum.take(Catalog.search("drawer"), 2), & &1.name)
    assert first.("date range") == "Date picker"
    assert first.("snackbar") == "Toast"
    assert first.("row_navigate") == "Data table"
    assert Catalog.search("zzzz") == []
  end

  test "every link in the sidebar leads to its page and marks it" do
    for %{path: path} <- Catalog.all() ++ Catalog.pages(), path not in ["/db", "/storage"] do
      marked =
        path
        |> page()
        |> LazyHTML.from_document()
        |> LazyHTML.query("#site-sidebar a[aria-current=page]")

      unless path == "/blocks/app-shell",
        do: assert(LazyHTML.attribute(marked, "href") == [path])
    end
  end

  test "a component that is still to be built is in the sidebar and nowhere else" do
    entries = for {"Agent", entries} <- Catalog.sidebar(), entry <- entries, do: entry
    assert length(entries) == 28

    for %{ready: false} = entry <- entries do
      lede = entry.path |> page() |> LazyHTML.from_document() |> LazyHTML.query(".lede")
      assert LazyHTML.text(lede) == entry.summary
      refute entry in Catalog.all()
      refute entry in Catalog.search(entry.name)
    end
  end

  test "the look of the agent pages goes along to the next one" do
    {:ok, view, _} = live(build_conn(), "/components/thinking")
    refute has_element?(view, ".stage[data-lantern-theme]")
    view |> element("#look button", "Beautiful") |> render_click()

    {:ok, view, _} = live(build_conn(), "/components/thinking?look=beautiful")
    assert has_element?(view, ".stage[data-lantern-theme=beautiful]")
    assert has_element?(view, "#site-sidebar a[href='/components/text?look=beautiful']")
    assert has_element?(view, "#site-sidebar a[href='/components/button']")
  end

  test "a script plays its frames, and Replay starts it again" do
    {:ok, view, _} = live(build_conn(), "/components/loading-state")
    shows = fn label -> has_element?(view, "#drive [role=status]", label) end

    assert shows.("Reading 12 files")
    Process.sleep(3100)
    assert shows.("Comparing suppliers")

    view |> element("button[phx-value-example=drive]") |> render_click()
    Process.sleep(20)
    assert shows.("Reading 12 files")
  end

  test "Enter in a field of the plan creates it, and removes or adds nothing" do
    form = "/components/diff-table" |> page() |> LazyHTML.from_document() |> LazyHTML.query("#tickets")
    submits = LazyHTML.query(form, "button:not([type=button])")
    assert submits |> LazyHTML.text() |> String.trim() == "Create"
  end

  test "the examples on the button page work" do
    {:ok, view, _} = live(build_conn(), "/components/button")
    view |> element("button[phx-click=bookmark]") |> render_click()
    assert has_element?(view, "button[phx-click=bookmark][aria-pressed=true]")
    view |> element("#save-form") |> render_submit()
    assert_push_event(view, "lantern:toast", %{})
  end

  test "shipping and refunding an order on the home page changes the numbers" do
    {:ok, view, html} = live(build_conn(), "/?order=1047")
    assert html =~ "$1,021"
    stats = fn -> view |> element("#orders .lui-stat-grid") |> render() end

    view |> element("#orders button", "Mark as shipped") |> render_click()
    refute has_element?(view, "#orders button", "Mark as shipped")
    assert stats.() =~ "$1,021"

    chart = view |> element("#orders-chart") |> render()
    view |> element("#orders-refund button[phx-click=refund]") |> render_click()
    assert stats.() =~ "$592"
    assert chart != view |> element("#orders-chart") |> render()
  end

  test "tickets move between the lists by drop and by button" do
    {:ok, view, _} = live(build_conn(), "/")
    list = fn key -> view |> element("#board-#{key}") |> render() end

    drop = %{"ids" => ["Export to CSV"], "from" => "next", "to" => "doing"}
    render_hook(view, "drop", Map.put(drop, "before_id", "Refund retries"))
    assert list.("doing") =~ ~r/Export to CSV.*Refund retries/s
    refute list.("next") =~ "Export to CSV"

    view |> element("button[phx-value-ticket='Export to CSV']") |> render_click()
    assert list.("done") =~ "Export to CSV"

    render_hook(view, "drop", %{drop | "ids" => ["not a ticket"]} |> Map.put("before_id", nil))
    refute render(view) =~ "not a ticket"
  end

  test "the index shows every component once, in one group" do
    tiles = page("/components") |> LazyHTML.from_document() |> LazyHTML.query(".tiles .still")

    assert Enum.sort(LazyHTML.attribute(tiles, "data-of")) ==
             Enum.sort(Enum.map(Catalog.all(), & &1.slug))

    for tile <- tiles, do: assert(tile |> LazyHTML.query("*") |> Enum.count() > 1)
    refute LazyHTML.to_html(tiles) =~ "phx-hook"
  end

  test "the sidebar marks the page, opens its group and remembers the others" do
    groups = fn html ->
      for group <-
            html |> LazyHTML.from_document() |> LazyHTML.query("#site-sidebar [data-expanded]"),
          do: group |> LazyHTML.attribute("title") |> hd()
    end

    sidebar = fn path, nav ->
      build_conn() |> put_req_cookie("nav", nav) |> get(path) |> html_response(200)
    end

    assert groups.(page("/components")) == []
    assert groups.(page("/components/button")) == ["Actions"]

    assert groups.(sidebar.("/components/button", "Lists-and-records.Tools")) == [
             "Actions",
             "Lists and records",
             "Tools"
           ]

    assert groups.(sidebar.("/components/slider", "%zz")) == ["Forms"]

    marked =
      "/components/button"
      |> page()
      |> LazyHTML.from_document()
      |> LazyHTML.query("[aria-current=page]")

    assert LazyHTML.text(marked) =~ "Button"

    for path <- ["/", "/app/login"], do: refute(page(path) =~ "site-sidebar")
  end

  test "the site changes nothing about the theme Lantern ships" do
    refute File.read!("assets/css/site.css") =~ ~r/--lantern-[a-z-]+\s*:|@font-face|\.lui-/
  end

  test "the frame does not show the version of the library this site is built with" do
    refute page("/") =~ to_string(Application.spec(:lantern_ui, :vsn))
  end

  test "search opens the page it found" do
    {:ok, view, _} = live(build_conn(), "/")
    search = element(view, "#search")
    assert render_hook(search, "search", %{"query" => "drawer"}) =~ "slides in from an edge"
    render_hook(search, "open", %{"value" => "/components/button"})
    assert_redirect(view, "/components/button")
  end

  test "old addresses redirect" do
    for {old, new} <- [
          {"/docs", "/components"},
          {"/docs/forms", "/components"},
          {"/docs/forms/buttons", "/components/button"},
          {"/docs/getting-started/theming", "/docs/foundations/colors"},
          {"/docs/blocks", "/blocks/dashboard"},
          {"/docs/feedback/toasts", "/components/toast"},
          {"/docs/data-display/data-table", "/components/data-table"},
          {"/components/menu", "/components/dropdown"},
          {"/components/state-glyph", "/components/status-glyph"},
          {"/components/nope", "/components"}
        ] do
      assert build_conn() |> get(old) |> redirected_to(301) == new
    end

    # Every component that goes away leads to a page that exists.
    for name <- ~w(menu action-bar date-range-popover resource-list inspector side-panel waterfall
                   meter navlist media-tile thumbnail price-grid scroll-area state-glyph) do
      "/components/" <> slug = build_conn() |> get("/components/#{name}") |> redirected_to(301)
      assert Catalog.get(slug), name
    end

    assert build_conn() |> get("/whats-new") |> redirected_to(301) =~ "CHANGELOG"
  end

  test "each kind of page gets its own styles" do
    refute page("/") =~ "legacy.css"
    assert page("/livecode") =~ "legacy.css"
  end

  test "pages load nothing from other hosts" do
    for path <- ["/", "/components", "/components/button", "/docs/foundations/colors"] do
      loaded =
        Regex.scan(~r/<(?:script|img|iframe|link)[^>]*(?:src|href)="([^"]+)"/, page(path),
          capture: :all_but_first
        )

      assert loaded != []
      for [url] <- loaded, do: assert(String.starts_with?(url, "/"), url)
    end
  end
end
