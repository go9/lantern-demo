defmodule LanternDemoWeb.Site.Search do
  @moduledoc "Search over components, guides, blocks and tools. Opens with ⌘K or Ctrl+K."
  use Phoenix.LiveComponent
  use LanternUI

  alias LanternDemoWeb.Site.Catalog

  @first ~w(button select data-table modal date-picker charts)

  def mount(socket), do: {:ok, find(socket, "")}

  def handle_event("search", %{"query" => query}, socket), do: {:noreply, find(socket, query)}

  def handle_event("open", %{"value" => "/components" <> _ = path}, socket),
    do: {:noreply, push_navigate(socket, to: path)}

  def handle_event("open", %{"value" => path}, socket), do: {:noreply, redirect(socket, to: path)}

  defp find(socket, ""), do: assign(socket, query: "", results: Enum.map(@first, &Catalog.get/1))

  defp find(socket, query),
    do: assign(socket, query: query, results: query |> Catalog.search() |> Enum.take(12))

  def render(assigns) do
    ~H"""
    <div>
      <.command
        id="search"
        label="Search Lantern"
        placeholder="Search by name or by what it does"
        on_search="search"
        on_select="open"
        target={@myself}
        debounce={60}
      >
        <.command_item :for={result <- @results} id={"result-#{result.path}-#{result.name}"} value={result.path}>
          {result.name}
          <:description>{result.summary}</:description>
        </.command_item>
        <.command_empty :if={@results == []}>Nothing matches “{@query}”. Try a plainer word.</.command_empty>
      </.command>
    </div>
    """
  end
end
