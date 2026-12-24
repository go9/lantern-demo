defmodule LanternDemoWeb.Examples.Agent.PromptBar do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  import Phoenix.LiveView, only: [allow_upload: 3, cancel_upload: 3, consume_uploaded_entries: 3]

  @models [
    %{id: "sprinkles-5", name: "Sprinkles 5", tag: "Flagship", maker: "Creamery"},
    %{id: "vanilla-1", name: "Vanilla 1", tag: "Basic", maker: "Creamery"},
    %{id: "freezer-burn", name: "Freezer Burn 0.4", tag: "Stale", maker: "Creamery"},
    %{id: "gelato-pro", name: "Gelato Pro", tag: "Fast", maker: "Dolce"},
    %{id: "sorbet-mini", name: "Sorbet Mini", tag: "Cheap", maker: "Dolce"}
  ]

  @flavors ~w(Pistachio Peach Mint Mango Vanilla Coffee)

  example :bar, "Rounded", "Type @ for sources and / for commands, or use the plus.", ~S"""
  <div style="max-width: 26.25rem; margin-inline: auto">
    <.prompt_bar
      id="bar"
      placeholder="Ask about your flavors"
      on_send="send"
      value={@bar.value}
      streaming={@bar.streaming}
      on_stop="stop"
      on_change="typed"
      upload={@uploads.pictures}
      on_remove="remove_picture"
      dictation
    >
      <:source name="Scoop data" description="Sales & churn metrics"><.icon name="chart-bar" /></:source>
      <:source name="Flavor records" description="26 makers, tags, links">
        <.icon name="circle-stack" />
      </:source>
      <:source name="Web search" description="Real-time news and info"><.icon name="globe-alt" /></:source>
      <:source name="Design files" description="Design-to-code workflows">
        <.icon name="photo" />
      </:source>
      <:source name="Team chat" description="Read and manage messages"><.icon name="cloud" /></:source>
      <:source
        name="Mail"
        description="Read and manage mail"
        connected={@bar.mail}
        on_click="connect"
      >
        <.icon name="inbox" />
      </:source>
      <:command name="compare" description="Flavor vs. last summer" />
      <:command name="churn-plan" description="Draft a churn schedule" />
      <:command name="restock" description="Build a reorder list" />
      <:command name="draft-email" description="Write a supplier email" />
      <:command name="summarize" description="Digest the thread so far" />
      <:tools>
        <.model_picker id="bar-model" value={@bar.model} on_change="model">
          <:model value="sprinkles-5" description="Flagship" flagship>Sprinkles 5</:model>
          <:model value="vanilla-1" description="Basic">Vanilla 1</:model>
          <:model value="freezer-burn" description="Stale">Freezer Burn 0.4</:model>
        </.model_picker>
      </:tools>
    </.prompt_bar>
  </div>
  """

  script(:bar, [
    {0, value: nil, streaming: false, mail: false, model: "vanilla-1"},
    {1200, value: "Compare pistachio weekends to last summer"},
    {1400, value: "", streaming: true},
    {2400, streaming: false},
    {900, model: "sprinkles-5"}
  ])

  example :draft,
          "A draft for each chat",
          "Type something, change the chat, come back. It is there after a reload too.",
          ~S"""
          <.stack>
            <.tabs_list active_tab={@chat} aria-label="Chat">
              <:tab :for={chat <- ~w(orders supplies)} name={chat} phx-click="chat">{String.capitalize(chat)}</:tab>
            </.tabs_list>
            <.prompt_bar id="drafts" on_send="send" draft={"demo-#{@chat}"} />
          </.stack>
          """

  example :small,
          "Small",
          "For the foot of a chat. The tools come when people write, and go when they leave it empty.",
          ~S"""
          <.prompt_bar id="small" size="sm" placeholder="Message the agent" on_send="send">
            <:command name="restock" description="Build a reorder list" />
            <:tools>
              <.model_picker id="small-model" value={@model} on_change="pick">
                <:model value="sprinkles-5" description="Flagship">Sprinkles 5</:model>
                <:model value="vanilla-1" description="Basic">Vanilla 1</:model>
              </.model_picker>
              <span style="font-size: 12px; color: var(--lantern-fg-muted)">$1.20 of $25</span>
              <.tooltip value="The agent remembers 124k of 200k tokens.">
                <.meter
                  shape="ring"
                  size="sm"
                  value={124}
                  max={200}
                  low={160}
                  high={190}
                  optimum={0}
                  label="Memory of the agent"
                  value_text="124k of 200k tokens"
                />
              </.tooltip>
            </:tools>
          </.prompt_bar>
          """

  example :pill, "Pill", "The same bar with round ends.", ~S"""
  <.prompt_bar id="pill" variant="pill" placeholder="Ask about your flavors" on_send="send">
    <:command name="restock" description="Build a reorder list" />
    <:command name="compare" description="Compare flavors or seasons" />
  </.prompt_bar>
  """

  example :files,
          "Files",
          "Pick, drop or paste them. A long paste becomes a file. A search can stand in the bar.",
          ~S"""
          <.prompt_bar
            id="files"
            placeholder="Drop a picture here"
            on_send="send_files"
            on_change="typed"
            upload={@uploads.files}
            on_remove="remove_file"
            paste_as_file={500}
          >
            <:tools>
              <.popover id="files-flavor">
                <.button type="button" size="sm" variant="ghost">{@flavor || "Flavor"}</.button>
                <:content>
                  <.search
                    id="files-search"
                    placeholder="Search flavors"
                    on_search="find_flavor"
                    on_select="take_flavor"
                  >
                    <:result :for={flavor <- @flavors} value={flavor}>{flavor}</:result>
                  </.search>
                </:content>
              </.popover>
            </:tools>
          </.prompt_bar>
          """

  example :large, "Large", "For an empty page, with a second way to send.", ~S"""
  <.prompt_bar id="large" size="lg" placeholder="What should we churn next?" on_send="send" ready={@order}>
    <:above>
      <.prompt_file :if={@order} name="Order 1042" on_remove="drop_order" />
    </:above>
    <:tools>
      <.model_picker
        id="large-model"
        value={@model}
        on_change="pick"
        search
        levels={[{"Low", "low"}, {"Medium", "medium"}, {"High", "high"}]}
        level={@level}
        on_level="level"
      >
        <:model :for={m <- @models} value={m.id} description={m.tag} group={m.maker}>
          {m.name}
        </:model>
        <:footer>For this chat only</:footer>
      </.model_picker>
    </:tools>
    <:action value="queue">Send when the answer is done</:action>
    <:action value="new">Send in a new chat</:action>
  </.prompt_bar>
  """

  example :refused, "When it cannot be sent", "The text stays until your server takes it.", ~S"""
  <.prompt_bar
    id="refused"
    value="Order twelve tubs of pistachio before the weekend rush"
    max_length={80}
    error={@error}
    on_send="refuse"
  />
  """

  example :disabled, "Disabled", "Nobody can write here now.", ~S"""
  <.prompt_bar id="disabled" placeholder="This chat is archived" on_send="send" disabled />
  """

  @keyboard [
    {["Enter"], "Sends, or takes the highlighted row of the menu."},
    {["Shift", "Enter"], "Starts a new line."},
    {["↓", "↑"], "Goes through the menu."},
    {["Tab"], "Takes the highlighted row while the menu is open."},
    {["Esc"], "Closes the menu and keeps the text."}
  ]
  @accessibility [
    "The focus stays in the field while a menu is open. Screen readers hear the highlighted row.",
    "Enter that ends a word in Japanese, Chinese or Korean does not send."
  ]

  def init(socket) do
    socket
    |> assign(
      models: @models,
      model: "vanilla-1",
      level: "medium",
      order: true,
      error: nil,
      chat: "orders",
      flavor: nil,
      flavors: Enum.take(@flavors, 3)
    )
    |> allow_upload(:pictures, accept: :any, max_entries: 3, auto_upload: true)
    |> allow_upload(:files,
      accept: :any,
      max_entries: 5,
      max_file_size: 2_000_000,
      auto_upload: true
    )
  end

  def handle_event("send", %{"action" => action}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Sent with the action #{action}.")}

  def handle_event("send", %{"message_id" => _}, socket) do
    consume_uploaded_entries(socket, :pictures, fn _, _ -> {:ok, nil} end)
    {:noreply, play(socket, :bar, [{0, value: nil, streaming: true}, {2400, streaming: false}])}
  end

  def handle_event("find_flavor", %{"query" => query}, socket) do
    found = Enum.filter(@flavors, &(String.downcase(&1) =~ String.downcase(query)))
    {:noreply, assign(socket, flavors: Enum.take(found, 3))}
  end

  def handle_event("take_flavor", %{"value" => flavor}, socket),
    do: {:noreply, assign(socket, flavor: flavor)}

  def handle_event("chat", %{"tab" => chat}, socket), do: {:noreply, assign(socket, chat: chat)}
  def handle_event("stop", _params, socket), do: change(socket, :bar, streaming: false)
  def handle_event("connect", _params, socket), do: change(socket, :bar, mail: true)
  def handle_event("model", %{"model" => id}, socket), do: change(socket, :bar, model: id)

  def handle_event("pick", %{"model" => id}, socket), do: {:noreply, assign(socket, model: id)}
  def handle_event("level", %{"level" => id}, socket), do: {:noreply, assign(socket, level: id)}
  def handle_event("drop_order", _params, socket), do: {:noreply, assign(socket, order: false)}
  def handle_event("typed", _params, socket), do: {:noreply, socket}

  def handle_event("remove_file", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :files, ref)}

  def handle_event("remove_picture", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :pictures, ref)}

  def handle_event("send_files", _params, socket) do
    names = consume_uploaded_entries(socket, :files, fn _, entry -> {:ok, entry.client_name} end)
    {:noreply, LanternUI.send_toast(socket, :success, "Sent #{length(names)} files.")}
  end

  def handle_event("refuse", _params, socket),
    do: {:noreply, assign(socket, error: "You have used all messages of today.")}

  # The person is faster than the script, which stops.
  defp change(socket, name, change), do: {:noreply, play(socket, name, [{0, change}, {1, []}])}
end
