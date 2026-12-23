defmodule LanternDemoWeb.Examples.Tabs do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :panels,
          "Views of one thing",
          "The server knows which tab is open and renders its panel.",
          ~S"""
          <.tabs id="ticket-tabs">
            <.tabs_list id="ticket-tabs-list" active_tab={@tab} variant="underline" aria-label="Ticket">
              <:tab name="activity" phx-click="tab" phx-value-tab="activity">Activity</:tab>
              <:tab name="files" phx-click="tab" phx-value-tab="files">
                Files
                <.badge size="sm">2</.badge>
              </:tab>
            </.tabs_list>
            <.tabs_panel name="activity" active={@tab == "activity"}>
              Tom changed the status to Doing.
            </.tabs_panel>
            <.tabs_panel name="files" active={@tab == "files"}>report-q4.pdf, logo.svg</.tabs_panel>
          </.tabs>
          """

  example :links, "In the address", "With patch, each tab is a link that people can share.", ~S"""
  <.tabs_list id="inbox-tabs" active_tab={@inbox} aria-label="Inbox">
    <:tab
      :for={name <- ~w(open snoozed closed)}
      name={name}
      patch={"/components/tabs?inbox=#{name}"}
    >
      {String.capitalize(name)}
    </:tab>
  </.tabs_list>
  """

  example :browser,
          "Without the server",
          "When every panel is small enough to be on the page already.",
          ~S"""
          <.tabs id="install" label="Install with" variant="underline">
            <:panel label="Igniter">
              <.copy_field id="igniter" prompt="$" value="mix igniter.install lantern_ui" />
            </:panel>
            <:panel label="mix.exs">
              <.copy_field id="mix-exs" value={~s({:lantern_ui, "~> 0.12"})} />
            </:panel>
          </.tabs>
          """

  example :close,
          "Tabs that close",
          "For what people open themselves. Delete closes the tab too.",
          ~S"""
          <.tabs_list id="open-files" active_tab={@file} aria-label="Open files">
            <:tab :for={file <- @files} name={file} phx-click="show-file" on_close="close-file">{file}</:tab>
          </.tabs_list>
          <p>{@file || "No open files"}</p>
          """

  example :switch, "Choose a view", "Without panels, make it a radio group.", ~S"""
  <.tabs_list id="period" size="sm" active_tab={@period} role="radiogroup" aria-label="Period">
    <:tab
      :for={period <- ~w(Day Week Month)}
      name={period}
      phx-click="period"
      phx-value-tab={period}
    >
      {period}
    </:tab>
  </.tabs_list>
  <p>
    Orders this {String.downcase(@period)}: {%{"Day" => 21, "Week" => 148, "Month" => 573}[@period]}
  </p>
  """

  @keyboard [
    {["→"], "Go to the next tab."},
    {["←"], "Go to the previous tab."},
    {["Enter"], "Open the tab."},
    {["Delete"], "Close a tab that can close."}
  ]

  def init(socket),
    do:
      assign(socket,
        tab: "activity",
        period: "Week",
        file: "router.ex",
        files: ~w(router.ex app.css mix.exs)
      )

  def params(params, socket),
    do:
      assign(socket, inbox: Enum.find(~w(open snoozed closed), "open", &(&1 == params["inbox"])))

  def handle_event("tab", %{"tab" => tab}, socket), do: {:noreply, assign(socket, tab: tab)}

  def handle_event("show-file", %{"tab" => file}, socket),
    do: {:noreply, assign(socket, file: file)}

  def handle_event("close-file", %{"tab" => file}, socket) do
    files = List.delete(socket.assigns.files, file)
    active = if socket.assigns.file == file, do: List.first(files), else: socket.assigns.file
    {:noreply, assign(socket, files: files, file: active)}
  end

  def handle_event("period", %{"tab" => period}, socket) when period in ~w(Day Week Month),
    do: {:noreply, assign(socket, period: period)}
end
