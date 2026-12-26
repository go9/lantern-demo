defmodule LanternDemoWeb.LooksLiveTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint LanternDemoWeb.Endpoint

  test "each page renders in each look" do
    for page <- ~w(overview projects requests settings),
        {look, theme} <- [{"beautiful", "beautiful"}, {"ember", "ember"}, {"shadcn", "shadcn"}, {"lantern", nil}] do
      {:ok, view, _} = live(build_conn(), "/looks/#{page}?look=#{look}")
      assert has_element?(view, ".lui-nav-item-active")

      if theme,
        do: assert(has_element?(view, "[data-lantern-theme=#{theme}] #looks")),
        else: refute(has_element?(view, "[data-lantern-theme]"))
    end
  end

  test "the look stays while you move through the app" do
    {:ok, view, _} = live(build_conn(), "/looks/projects?look=shadcn")
    view |> element(".lui-nav-item", "Settings") |> render_click()
    assert_patch(view, "/looks/settings?look=shadcn")
  end

  test "the search narrows the list" do
    {:ok, view, _} = live(build_conn(), "/looks/projects")
    html = view |> element("form[role=search]") |> render_change(%{query: "pay"})
    assert html =~ "acme/payments"
    refute html =~ "acme/checkout"
  end
end
