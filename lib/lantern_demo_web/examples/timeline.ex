defmodule LanternDemoWeb.Examples.Timeline do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :steps,
          "Progress of a task",
          "The status colors the marker and the label says it in words.",
          ~S"""
          <.timeline>
            <.timeline_item status="done" label="Done" at="14:02" title="Build" />
            <.timeline_item
              status={if @released, do: "done", else: "active"}
              label={if @released, do: "Done", else: "Waiting for you"}
              at="14:06"
              title="Approve"
            >
              <.button :if={!@released} size="sm" phx-click="approve">Approve the release</.button>
            </.timeline_item>
            <.timeline_item
              status={if @released, do: "active", else: "pending"}
              label={if @released, do: "Now", else: "Next"}
              title="Release"
            />
          </.timeline>
          """

  example :detail, "With details", "People open the details when they need them.", ~S"""
  <.timeline>
    <.timeline_item id="deploy-7" status="danger" label="Failed" at="10:32" title="Deploy of api">
      <:detail>The health check did not answer within 30 seconds.</:detail>
    </.timeline_item>
    <.timeline_item status="done" label="Done" at="10:34" title="Rolled back" />
  </.timeline>
  """

  example :history,
          "Times first",
          "Put the times in a column when people look for a moment. A marker can be a person.",
          ~S"""
          <.timeline label_position="leading">
            <.timeline_item at="09:15" title="Tom changed the status to Doing" />
            <.timeline_item at="11:40" title="Priya added a file" icon="document" />
            <.timeline_item at="16:05" title="Tom closed the ticket">
              <:marker><.avatar initials="TB" size="xs" /></:marker>
            </.timeline_item>
          </.timeline>
          """

  def init(socket), do: assign(socket, released: false)
  def handle_event("approve", _params, socket), do: {:noreply, assign(socket, released: true)}
end
