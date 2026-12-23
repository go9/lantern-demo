defmodule LanternDemoWeb.Examples.Tabs do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :panels,
          "Views of one thing",
          "The server knows which tab is open and renders its panel.",
          ~S"""
          <.tabs>
            <.tabs_list active_tab={@tab} variant="underline" aria-label="Ticket">
              <:tab name="activity" phx-click="tab">Activity</:tab>
              <:tab name="files" phx-click="tab">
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
  <.tabs_list active_tab={@inbox} aria-label="Inbox">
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
          <.tabs id="install" label="Install Postgres on" variant="underline">
            <:panel label="macOS">
              <.copy_field id="install-mac" prompt="$" value="brew install postgresql@18" />
            </:panel>
            <:panel label="Ubuntu">
              <.copy_field id="install-ubuntu" prompt="$" value="sudo apt install postgresql" />
            </:panel>
          </.tabs>
          """

  example :close,
          "Tabs that close",
          "For what people open themselves. Delete closes the tab too.",
          ~S"""
          <.tabs_list id="open-files" active_tab={@file} aria-label="Open files">
            <:tab :for={file <- @files} name={file} phx-click="show-file" on_close="close-file"><span>{file}</span></:tab>
          </.tabs_list>
          <.button size="icon-sm" variant="ghost" label="New file" phx-click="new-file">
            <.icon name="plus" />
          </.button>
          <p>{@file || "No open files"}</p>
          """

  example :switch, "Choose a view", "Without panels, make it a radio group.", ~S"""
  <.tabs_list size="sm" active_tab={@period} role="radiogroup" aria-label="Period">
    <:tab
      :for={period <- ~w(Day Week Month)}
      name={period}
      phx-click="period"
    >
      {period}
    </:tab>
  </.tabs_list>
  <p>
    Orders this {String.downcase(@period)}: {%{"Day" => 21, "Week" => 148, "Month" => 573}[@period]}
  </p>
  """

  example :small,
          "Two or three words",
          "Size xs is round and as low as a small button. Here each word is a link.",
          ~S"""
          <.tabs_list size="xs" active_tab={@inbox} aria-label="Inbox view">
            <:tab :for={name <- ~w(open snoozed closed)} name={name} patch={"/components/tabs?inbox=#{name}"}>
              {name}
            </:tab>
          </.tabs_list>
          """

  @keyboard [
    {["→"], "Go to the next tab."},
    {["←"], "Go to the previous tab."},
    {["Home"], "Go to the first tab."},
    {["End"], "Go to the last tab."},
    {["Enter"], "Open the tab."},
    {["Delete"], "Close a tab that can close."}
  ]

  def init(socket),
    do:
      assign(socket,
        tab: "activity",
        period: "Week",
        file: "router.ex",
        files: ~w(router.ex app.css customer_orders_controller_test.exs)
      )

  def params(params, socket),
    do:
      assign(socket, inbox: Enum.find(~w(open snoozed closed), "open", &(&1 == params["inbox"])))

  def handle_event("tab", %{"tab" => tab}, socket), do: {:noreply, assign(socket, tab: tab)}

  def handle_event("show-file", %{"tab" => file}, socket),
    do: {:noreply, assign(socket, file: file)}

  def handle_event("new-file", _params, socket) do
    name = Enum.find(Stream.map(1..100, &"untitled-#{&1}.ex"), &(&1 not in socket.assigns.files))
    {:noreply, assign(socket, files: socket.assigns.files ++ [name], file: name)}
  end

  def handle_event("close-file", %{"tab" => file}, socket) do
    files = List.delete(socket.assigns.files, file)
    active = if socket.assigns.file == file, do: List.first(files), else: socket.assigns.file
    {:noreply, assign(socket, files: files, file: active)}
  end

  def handle_event("period", %{"tab" => period}, socket) when period in ~w(Day Week Month),
    do: {:noreply, assign(socket, period: period)}
end
