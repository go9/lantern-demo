defmodule LanternDemoWeb.Examples.Agent.SelectionActions do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  @lead "Pistachio holds the top slot all weekend. "
  @old "Churn it first thing Saturday so the batch has time to firm up before the afternoon rush."
  @new "Churn pistachio first thing Saturday so the batch has time to fully firm before the afternoon rush."
  @labels %{
    "improve" => "Improving…",
    "shorten" => "Shortening…",
    "tone" => "Changing tone…",
    "grammar" => "Editing…",
    "prompt" => "Editing…"
  }

  example :rewrite, "Rewrite", "The passage is marked already. Choose what should happen.", ~S"""
  <.selection_actions id="rewrite" on_action="rewrite" state={@rewrite.state} label={@rewrite.label}>
    <p id="tip" phx-no-format>{@rewrite.before}<.selected_text :if={@rewrite.text} id="passage" text={@rewrite.text} streaming={@rewrite.streaming} />{@rewrite.after}</p>
    <:action name="explain"><.icon name="chat-bubble-left-ellipsis" /> Explain</:action>
    <:action name="improve"><.icon name="sparkles" /> Improve</:action>
    <:action name="shorten" more><.icon name="scissors" /> Shorten</:action>
    <:action name="tone" more><.icon name="face-smile" /> Tone</:action>
    <:action name="grammar" more><.icon name="bars-3-bottom-left" /> Grammar</:action>
  </.selection_actions>
  """

  script(:rewrite, [
    {0, before: @lead, text: nil, after: @old, state: "idle", label: nil, streaming: false},
    {280, text: @old, after: nil}
  ])

  example :select,
          "Your own selection",
          "Select some words in the text. The server gets them.",
          ~S"""
          <.selection_actions id="select" on_action="look" prompt={false}>
            <p id="intro">
              A soft serve machine holds the mix just below freezing and adds air while it turns. More air
              makes it light, and less air makes it dense.
            </p>
            <p id="care">Clean the nozzle every evening. Milk that dries in there spoils the first cup.</p>
            <:action name="explain"><.icon name="chat-bubble-left-ellipsis" /> Explain</:action>
            <:action name="translate"><.icon name="globe-alt" /> Translate</:action>
          </.selection_actions>
          <p :if={@seen}>{@seen["action"]}: “{@seen["text"]}”</p>
          """

  example :working,
          "Working",
          "The bar says what the agent does. The passage stays marked.",
          ~S"""
          <.selection_actions id="working" on_action="look" state="working" label="Translating…">
            <p id="note" phx-no-format>Close at six. <.selected_text id="note-part" text="Clean the machine first." /></p>
          </.selection_actions>
          """

  @keyboard [
    {["Tab"], "Goes to the text, and from there to the actions."},
    {["←", "→"], "Select a word."},
    {["Shift", "→"], "Selects one more word."},
    {["Enter"], "Uses the focused action, or sends what you typed."},
    {["Escape"], "Drops the selection and goes back to the text."}
  ]
  @accessibility [
    "Screen readers hear that the agent is working and that the new text is ready.",
    "The focus stays in the bar while its buttons change."
  ]

  def init(socket), do: assign(socket, seen: nil)

  def handle_event("look", seen, socket), do: {:noreply, assign(socket, seen: seen)}

  def handle_event("rewrite", %{"action" => "explain"}, socket),
    do: {:noreply, LanternUI.send_toast(socket, :info, "Saturday mornings are cold and quiet.")}

  def handle_event("rewrite", %{"action" => "keep"}, socket) do
    %{before: before, text: text, after: rest} = socket.assigns.rewrite
    {:noreply, idle(socket, "#{before}#{text}#{rest}")}
  end

  def handle_event("rewrite", %{"action" => "discard"}, socket) do
    %{before: before, old: old, after: rest} = socket.assigns.rewrite
    {:noreply, idle(socket, "#{before}#{old}#{rest}")}
  end

  # What the person wants anew is still the passage from before.
  def handle_event("rewrite", %{"action" => "retry"}, socket),
    do: {:noreply, work(socket, socket.assigns.rewrite.label)}

  def handle_event("rewrite", %{"action" => action, "text" => old, "before" => before}, socket) do
    now = socket.assigns.rewrite
    rest = String.replace_prefix("#{now.before}#{now.text}#{now.after}", before <> old, "")

    socket
    |> play(:rewrite, [{0, before: before, old: old, text: old, after: rest}])
    |> work(@labels[action])
    |> then(&{:noreply, &1})
  end

  defp idle(socket, text) do
    play(socket, :rewrite, [{0, before: text, text: nil, after: nil, state: "idle", label: nil}])
  end

  defp work(socket, label) do
    old = socket.assigns.rewrite.old
    new = if old == @old, do: @new, else: "#{old} (rewritten)"

    play(socket, :rewrite, [
      {0, state: "working", label: label, text: old, streaming: false},
      {700, text: new, streaming: true},
      {600, streaming: false, state: "review"}
    ])
  end
end
