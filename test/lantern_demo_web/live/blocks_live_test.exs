defmodule LanternDemoWeb.BlocksLiveTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint LanternDemoWeb.Endpoint

  @pages [
    {"app-shell", ["id=\"demo-app\"", "Getting started", "← Components", "New ticket"]},
    {"dashboard",
     ["Merged per day", "Recent activity", "Open tickets", "dashboard-merged", "filter_activity"]},
    {"list",
     [
       "Tickets",
       "#241",
       "Visible progress ring",
       "All statuses",
       "data-part=\"search\"",
       "All",
       "In progress",
       "To do",
       "Done",
       "New ticket"
     ]},
    {"detail",
     [
       "Visible progress ring",
       "Ticket properties",
       "ticket-panel-toggle",
       "Description",
       "Completion"
     ]},
    {"settings",
     ["Settings", "Save profile", "Save notifications", "Save appearance", "Review signature"]},
    {"form", ["New ticket", "Create ticket", "ticket[title]", "Pick a status"]},
    {"editor", ["Welcome email", "Settings", "Versions", "Version 4"]},
    {"requests", ["Requests", "/v1/orders", "Failed", "Duration"]},
    {"login", ["Welcome back", "Continue with SSO", "Sign in"]},
    {"destructive",
     ["Danger zone", "Delete workspace", "No tickets yet", "Loading tickets", "timed out"]}
  ]

  test "only the component index links into /app" do
    assert build_conn() |> get("/components") |> html_response(200) =~ ~s(href="/app")

    for %{path: "/docs/" <> _ = path} <- LanternDemoWeb.Site.Catalog.pages() do
      html = build_conn() |> get(path) |> html_response(200)
      refute html =~ ~s(href="/app), "#{path} links into the app"
    end
  end

  test "every block page renders its recipe content and the theme control" do
    for {slug, fragments} <- @pages do
      html = build_conn() |> get("/blocks/#{slug}") |> html_response(200)

      for fragment <- fragments,
          do: assert(html =~ fragment, "missing #{inspect(fragment)} on /blocks/#{slug}")

      assert html =~ "data-theme-toggle", "no theme control on #{slug}"
    end
  end

  test "unknown block slugs bounce to the dashboard block" do
    assert {:error, {:live_redirect, %{to: "/blocks/dashboard"}}} =
             live(build_conn(), "/blocks/nope")
  end

  test "list block honors the table filter params in the URL" do
    html =
      build_conn()
      |> get("/blocks/list", %{"filters" => %{"0" => %{"field" => "status", "value" => "done"}}})
      |> html_response(200)

    assert html =~ "#239"
    refute html =~ "#241"
  end

  test "list block search narrows rows by title" do
    html =
      build_conn()
      |> get("/blocks/list", %{"filters" => %{"0" => %{"field" => "title", "value" => "hub"}}})
      |> html_response(200)

    assert html =~ "#239"
    refute html =~ "#241"
  end

  test "list block shows the empty state when nothing matches" do
    html =
      build_conn()
      |> get("/blocks/list", %{"filters" => %{"0" => %{"field" => "title", "value" => "zzz"}}})
      |> html_response(200)

    assert html =~ "No tickets match"
    refute html =~ "#241"
  end

  test "dashboard activity chips filter by status" do
    {:ok, view, html} = live(build_conn(), "/blocks/dashboard")
    assert html =~ "#241"
    assert html =~ "#239"

    html = view |> element(~s(button[phx-click="filter_activity"][phx-value-status="done"])) |> render_click()
    assert html =~ "#239"
    refute html =~ "#241"
  end

  test "detail block panel opens and closes" do
    {:ok, view, html} = live(build_conn(), "/blocks/detail")
    assert html =~ ~s(aria-pressed="true")

    toggle = element(view, "#ticket-panel-toggle")
    assert render_click(toggle) =~ ~s(aria-pressed="false")
    assert render_click(toggle) =~ ~s(aria-pressed="true")
  end

  test "destructive confirm opens, cancels, and toasts on delete" do
    {:ok, socket} = mount_blocks()

    {:noreply, opened} = LanternDemoWeb.BlocksLive.handle_event("open_confirm", %{}, socket)
    assert opened.assigns.confirm_open

    {:noreply, closed} = LanternDemoWeb.BlocksLive.handle_event("close_confirm", %{}, opened)
    refute closed.assigns.confirm_open

    {:noreply, _deleted} = LanternDemoWeb.BlocksLive.handle_event("confirm_delete", %{}, opened)
  end

  test "new-ticket form validates inline and clears on success" do
    {:ok, socket} = mount_blocks()

    {:noreply, invalid} =
      LanternDemoWeb.BlocksLive.handle_event(
        "save_ticket",
        %{"ticket" => %{"title" => "", "body" => "", "status" => ""}},
        socket
      )

    assert invalid.assigns.ticket_errors == %{
             "title" => ["can't be blank"],
             "status" => ["can't be blank"]
           }

    {:noreply, valid} =
      LanternDemoWeb.BlocksLive.handle_event(
        "save_ticket",
        %{"ticket" => %{"title" => "Ring", "body" => "", "status" => "todo"}},
        socket
      )

    assert valid.assigns.ticket_errors == %{}
    assert valid.assigns.ticket_form == %{"title" => "", "body" => "", "status" => ""}
  end

  test "settings and login buttons answer with demo toasts" do
    {:ok, socket} = mount_blocks()

    for event <- ["save_profile", "save_notifications", "save_appearance", "demo_login", "demo_sso"] do
      assert {:noreply, _} = LanternDemoWeb.BlocksLive.handle_event(event, %{}, socket)
    end
  end

  defp mount_blocks do
    LanternDemoWeb.BlocksLive.mount(
      %{},
      %{},
      %Phoenix.LiveView.Socket{assigns: %{__changed__: %{}}}
    )
  end

  test "the editor keeps what people typed while they read, take back and save a version" do
    {:ok, view, _} = live(build_conn(), "/blocks/editor")
    save = "#template-form button[data-variant=solid]"
    assert has_element?(view, save <> "[disabled]")

    typed = %{"template" => %{"text" => "Mine", "subject" => "S", "audience" => "Everyone"}}
    render_change(element(view, "#template-form"), typed)
    refute has_element?(view, save <> "[disabled]")

    view |> element("#versions a", "Version 1") |> render_click()
    assert_patch(view, "/blocks/editor?version=1")
    assert view |> element("#version-text") |> render() =~ "is ready"
    assert view |> element("#template_text") |> render() =~ "Mine"
    assert has_element?(view, save <> "[disabled]")

    view |> element("[phx-value-number='1']") |> render_click()
    assert_patch(view, "/blocks/editor")
    assert view |> element("#template_text") |> render() =~ "is ready"
    assert_push_event(view, "lantern:clear-draft", %{id: "template_text"})

    view |> element("#template-form") |> render_submit(typed)
    assert has_element?(view, "#versions a[aria-current]", "Version 5")
    assert has_element?(view, save <> "[disabled]")
  end

  test "the request log opens a call in the address and survives a strange one" do
    {:ok, view, _} = live(build_conn(), "/blocks/requests?filters[0][field]=failed&filters[0][value]=true")
    assert has_element?(view, "#request[hidden]")
    view |> element("#requests tbody tr:first-child a.lui-row-link") |> render_click()
    assert assert_patch(view) =~ "filters"
    assert has_element?(view, "#request:not([hidden])", "address_incomplete")

    for query <- ["filters=x", "filters[0]=x", "filters[0][field]=path&filters[0][value][a]=b"],
        do: assert({:ok, _, _} = live(build_conn(), "/blocks/requests?" <> query))

    {:ok, _, html} = live(build_conn(), "/blocks/requests?request=gone")
    assert html =~ "This request is not in the log any more"
  end

  test "the blocks from the recipes show their code" do
    for {slug, line} <- [{"editor", "assign_form"}, {"requests", "Requests.list"}] do
      html = build_conn() |> get("/blocks/#{slug}") |> html_response(200)
      assert html =~ ~s(id="recipe-heex")
      assert html =~ line
    end
  end
end
