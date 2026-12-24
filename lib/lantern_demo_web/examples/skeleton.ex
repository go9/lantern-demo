defmodule LanternDemoWeb.Examples.Skeleton do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :swap,
          "Until the data is here",
          "Use the same shape and height as the content, so nothing jumps. It is seen after 150 ms, so what loads quickly has no flash before it.",
          ~S"""
          <.list_row :if={!@loading} title="Priya Shah" description="Admin">
            <:leading><.avatar initials="PS" /></:leading>
          </.list_row>
          <div :if={@loading} style="display: flex; align-items: center; gap: 10px; padding: 8px 12px">
            <.skeleton variant="circle" label="Loading the person" />
            <.stack gap="sm">
              <.skeleton variant="text" style="width: 90px" />
              <.skeleton variant="text" style="width: 50px" />
            </.stack>
          </div>
          <p><.button size="sm" phx-click="load" disabled={@loading}>Load again</.button></p>
          """

  example :shapes, "Shapes", "Block, line of text and circle.", ~S"""
  <.stack>
    <.skeleton style="height: 80px" />
    <.skeleton variant="text" />
    <.skeleton variant="circle" />
  </.stack>
  """

  example :card, "A card", "Combine them to draw the page that is coming.", ~S"""
  <.card title="Revenue">
    <.stack>
      <.skeleton variant="text" style="width: 30%" />
      <.skeleton style="height: 120px" />
    </.stack>
  </.card>
  """

  def init(socket), do: assign(socket, loading: false)

  def handle_event("load", _params, socket) do
    Process.send_after(self(), "loaded", 1500)
    {:noreply, assign(socket, loading: true)}
  end

  def handle_event("loaded", _params, socket), do: {:noreply, assign(socket, loading: false)}
end
