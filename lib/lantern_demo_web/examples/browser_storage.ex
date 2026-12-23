defmodule LanternDemoWeb.Examples.BrowserStorage do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @news [
    {"a1", "The shop closes at 4 pm on Friday"},
    {"a2", "New boxes are in hall B"},
    {"a3", "The printer has moved"}
  ]

  example :dismiss,
          "Dismissed for good",
          "Dismiss one and load the page again. The count follows, because the page knows.",
          ~S"""
          <.browser_storage key="demo-news" on_load="kept" />
          <.stack>
            <p>News <.badge size="sm">{length(@news)}</.badge></p>
            <.list_rows label="News">
              <.list_row :for={{id, title} <- @news} id={"news-#{id}"} title={title}>
                <:actions>
                  <.button size="xs" variant="ghost" phx-click="dismiss" phx-value-id={id}>Dismiss</.button>
                </:actions>
              </.list_row>
            </.list_rows>
            <div><.button size="sm" phx-click="forget">Show all again</.button></div>
          </.stack>
          """

  example :field, "A choice that stays", "The page opens the way you left it.", ~S"""
  <.browser_storage key="demo-view" on_load="kept" />
  <.tabs_list active_tab={@view} aria-label="View">
    <:tab :for={view <- ~w(list board)} name={view} phx-click="view">{String.capitalize(view)}</:tab>
  </.tabs_list>
  """

  example :notice, "A notice once", "Close it and it stays closed in this browser.", ~S"""
  <.browser_storage key="demo-notice" on_load="kept" />
  <.alert :if={@notice} title="Orders have a new address">
    <:actions><.button size="sm" phx-click="close">Close</.button></:actions>
  </.alert>
  <.button :if={!@notice} size="sm" phx-click="open">Show the notice</.button>
  """

  @accessibility ["Nobody sees or hears it. Tell people what stays, if that can surprise them."]

  def init(socket), do: assign(socket, news: @news, dismissed: [], view: "list", notice: true)

  # What a browser sends is input like any other.
  def handle_event("kept", %{"key" => "demo-news", "value" => ids}, socket) when is_list(ids),
    do: {:noreply, dismissed(socket, ids)}

  def handle_event("kept", %{"key" => "demo-view", "value" => view}, socket)
      when view in ~w(list board),
      do: {:noreply, assign(socket, view: view)}

  def handle_event("kept", %{"key" => "demo-notice", "value" => false}, socket),
    do: {:noreply, assign(socket, notice: false)}

  def handle_event("kept", _params, socket), do: {:noreply, socket}

  def handle_event("dismiss", %{"id" => id}, socket) do
    ids = [id | socket.assigns.dismissed]
    {:noreply, socket |> dismissed(ids) |> LanternUI.store("demo-news", ids)}
  end

  def handle_event("forget", _params, socket),
    do: {:noreply, socket |> dismissed([]) |> LanternUI.store("demo-news", nil)}

  def handle_event("view", %{"tab" => view}, socket),
    do: {:noreply, socket |> assign(view: view) |> LanternUI.store("demo-view", view)}

  def handle_event("close", _params, socket),
    do: {:noreply, socket |> assign(notice: false) |> LanternUI.store("demo-notice", false)}

  def handle_event("open", _params, socket),
    do: {:noreply, socket |> assign(notice: true) |> LanternUI.store("demo-notice", nil)}

  defp dismissed(socket, ids),
    do: assign(socket, dismissed: ids, news: Enum.reject(@news, fn {id, _title} -> id in ids end))
end
