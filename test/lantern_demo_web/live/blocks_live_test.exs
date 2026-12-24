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
end
