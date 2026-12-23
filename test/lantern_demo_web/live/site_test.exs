defmodule LanternDemoWeb.SiteTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias LanternDemoWeb.Examples
  alias LanternDemoWeb.Site.Catalog

  @endpoint LanternDemoWeb.Endpoint
  @deprecated_modules [
    LanternUI.Components.IconButton,
    LanternUI.Components.ProgressRing,
    LanternUI.Components.Segmented
  ]

  defp page(path), do: build_conn() |> get(path) |> html_response(200)

  test "the catalog lists every component the library exports, once" do
    listed = Enum.map(Catalog.all(), & &1.module)

    assert Enum.sort(listed) ==
             Enum.uniq(Map.values(LanternUI.__components__()) -- @deprecated_modules)
             |> Enum.sort()
  end

  test "everyday words find the component" do
    first = fn query -> hd(Catalog.search(query)).name end
    assert first.("combobox") == "Autocomplete"
    assert "Sheet" in Enum.map(Enum.take(Catalog.search("drawer"), 2), & &1.name)
    assert first.("date range") == "Date range popover"
    assert first.("snackbar") == "Toast"
    assert first.("row_navigate") == "Data table"
    assert Catalog.search("zzzz") == []
  end

  test "every component link leads to a page" do
    for %{path: path} <- Catalog.all() ++ Catalog.pages(), path not in ["/db", "/storage"] do
      assert page(String.replace(path, ~r/#.*/, "")) =~ "<main", path
    end
  end

  test "the button page shows the source that runs, and every declared attribute" do
    html = page("/components/button")
    document = LazyHTML.from_document(html)

    for {name, _} <- Examples.Button.examples() do
      shown = document |> LazyHTML.query("#code-#{name}") |> LazyHTML.text()
      file = File.read!("lib/lantern_demo_web/examples/button/#{name}.html.heex")
      assert shown == String.trim(file)
    end

    names = document |> LazyHTML.query("#attributes td:first-child") |> LazyHTML.text()

    for {_, spec} <- Catalog.functions(Catalog.get("button")),
        attr <- spec.attrs,
        do: assert(names =~ to_string(attr.name))
  end

  test "the examples on the button page work" do
    {:ok, view, _} = live(build_conn(), "/components/button")
    view |> element("#delete-draft button", "Delete draft") |> render_click()
    assert_push_event(view, "lantern:toast", %{})
  end

  test "changing a setting on the home page changes the forecast" do
    {:ok, view, html} = live(build_conn(), "/?light=kestrel-point")
    assert html =~ "Below reserve at"

    form = form(view, "#settings-kestrel-point")
    refute render_change(form, %{"brightness" => "10"}) =~ "Below reserve at"
    assert render_change(form, %{"brightness" => "100", "horn" => "true"}) =~ "Below reserve at"
    assert render_change(form, %{"brightness" => ""}) =~ "Harbour lights"
  end

  test "the forecast on the home page starts with two different lines" do
    [before, yours] =
      page("/")
      |> LazyHTML.from_document()
      |> LazyHTML.query("#harbour-chart path[stroke]")
      |> LazyHTML.attribute("d")
      |> Enum.take(2)

    assert before != yours
  end

  test "jobs move between the lists by drop and by button" do
    {:ok, view, _} = live(build_conn(), "/")
    list = fn key -> view |> element("#board-#{key}") |> render() end

    drop = %{"ids" => ["Order lamp oil"], "from" => "next", "to" => "doing"}
    render_hook(view, "drop", Map.put(drop, "before_id", "Survey Long Ledge"))
    assert list.("doing") =~ ~r/Order lamp oil.*Survey Long Ledge/s
    refute list.("next") =~ "Order lamp oil"

    view |> element("button[phx-value-job='Order lamp oil']") |> render_click()
    assert list.("done") =~ "Order lamp oil"

    render_hook(view, "drop", %{drop | "ids" => ["not a job"]} |> Map.put("before_id", nil))
    refute render(view) =~ "not a job"
  end

  test "the index shows every component once, in one group" do
    tiles = page("/components") |> LazyHTML.from_document() |> LazyHTML.query(".tiles .still")

    assert Enum.sort(LazyHTML.attribute(tiles, "data-of")) ==
             Enum.sort(Enum.map(Catalog.all(), & &1.slug))

    for tile <- tiles, do: assert(tile |> LazyHTML.query("*") |> Enum.count() > 1)
    refute LazyHTML.to_html(tiles) =~ "phx-hook"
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
          {"/components/toast", "/docs/feedback/toasts"},
          {"/components/state-glyph", "/docs/foundations/status#state-glyph"},
          {"/components/data-table", "/docs/data-display/data-table"},
          {"/components/nope", "/components"}
        ] do
      assert build_conn() |> get(old) |> redirected_to(301) == new
    end

    assert build_conn() |> get("/whats-new") |> redirected_to(301) =~ "CHANGELOG"
  end

  test "each kind of page gets its own styles" do
    refute page("/") =~ "legacy.css"
    assert page("/docs/forms/select") =~ "legacy.css"
    refute page("/app/login") =~ ~s(class="site")
  end

  test "pages load nothing from other hosts" do
    for path <- ["/", "/components", "/components/button", "/docs/forms/select"] do
      loaded =
        Regex.scan(~r/<(?:script|img|iframe|link)[^>]*(?:src|href)="([^"]+)"/, page(path),
          capture: :all_but_first
        )

      assert loaded != []
      for [url] <- loaded, do: assert(String.starts_with?(url, "/"), url)
    end
  end
end
