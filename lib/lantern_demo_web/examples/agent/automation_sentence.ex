defmodule LanternDemoWeb.Examples.Agent.AutomationSentence do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @options [
    %{id: "review", kind: "trigger", label: "a review comes in", after: "when"},
    %{id: "ticket", kind: "trigger", label: "a ticket is opened", after: "when"},
    %{id: "order", kind: "trigger", label: "an order ships", after: "when"},
    %{id: "freezer", kind: "trigger", label: "a freezer runs warm", after: "when"},
    %{id: "melted", kind: "filter", label: "melted", after: "mentioning"},
    %{id: "pistachio", kind: "filter", label: "pistachio", after: "mentioning"},
    %{id: "late", kind: "filter", label: "late delivery", after: "mentioning"},
    %{id: "summarize", kind: "action", label: "summarize it", after: ","},
    %{id: "reply", kind: "action", label: "draft a reply", after: ","},
    %{id: "issue", kind: "action", label: "open an issue", after: ","},
    %{id: "shop-ops", kind: "channel", label: "#shop-ops", description: "42 people"},
    %{id: "support", kind: "channel", label: "#support-team", description: "18 people"},
    %{id: "flavors", kind: "channel", label: "#flavor-lab", description: "6 people"},
    %{
      id: "weekdays",
      kind: "schedule",
      label: "every weekday at 9 am",
      description: "Monday to Friday"
    },
    %{id: "daily", kind: "schedule", label: "every day at 8 am", description: "Daily"},
    %{id: "monday", kind: "schedule", label: "every Monday at 9 am", description: "Weekly"},
    %{id: "friday", kind: "schedule", label: "every Friday at 4 pm", description: "Weekly"}
  ]

  example :rule,
          "Sentence",
          "Watch the agent write it, then click a tag or go on writing yourself.",
          ~S"""
          <.automation_sentence
            id="rule"
            value={@rule.value}
            writing={@rule.writing}
            ready={ready?(@rule.value)}
            enabled={@rule.enabled}
            on_change="write"
            on_toggle="toggle"
          >
            <:option
              :for={option <- @options}
              value={option.id}
              label={option.label}
              kind={option.kind}
              after={option[:after]}
              description={option[:description]}
            />
          </.automation_sentence>
          """

  script(
    :rule,
    [{0, value: "", writing: true, enabled: nil}]
    |> write("", "When a r", 600)
    |> write("When {review} ", "", 900)
    |> write("When {review} ", "mentioning mel", 350)
    |> write("When {review} mentioning {melted}", "", 600)
    |> write("When {review} mentioning {melted}", ", sum", 300)
    |> write("When {review} mentioning {melted}, {summarize} ", "", 600)
    |> write("When {review} mentioning {melted}, {summarize} ", "and post to #sh", 300)
    |> write("When {review} mentioning {melted}, {summarize} and post to {shop-ops} ", "", 600)
    |> write(
      "When {review} mentioning {melted}, {summarize} and post to {shop-ops} ",
      "every wee",
      300
    )
    |> write(
      "When {review} mentioning {melted}, {summarize} and post to {shop-ops} {weekdays}",
      ".",
      600
    )
    |> Kernel.++([{1100, enabled: true, writing: false}])
  )

  example :logo, "Your own icons", "A logo in place of the icon, and no switch.", ~S"""
  <.automation_sentence id="logo" title="When to tell me" value={@logo} on_change="logo">
    <:option value="waves" label="the sea is calm" kind="trigger" after="when">
      <img src="/waves.svg" alt="" />
    </:option>
    <:option value="mail" label="send me an email" kind="action" after="," />
  </.automation_sentence>
  """

  example :blank,
          "From nothing",
          "The options come up as you write. It can be turned on once it says when and what.",
          ~S"""
          <.automation_sentence
            id="blank"
            title="New automation"
            placeholder="When an order ships, …"
            value={@blank.value}
            ready={ready?(@blank.value)}
            enabled={@blank.enabled}
            on_change="blank"
            on_toggle="blank-toggle"
          >
            <:option
              :for={option <- @options}
              value={option.id}
              label={option.label}
              kind={option.kind}
              after={option[:after]}
            />
          </.automation_sentence>
          """

  @keyboard [
    {["Tab"],
     "Takes the option that stands in grey. Without one it goes on to the next control."},
    {["↑", "↓"], "Goes through the options."},
    {["Esc"], "Puts the options away until you write on."},
    {["Backspace"], "Right after a tag, takes it out."},
    {["Shift", "Tab"], "Goes back to the tags. Enter opens one."},
    {["Enter"], "Turns it on when it is ready."}
  ]
  @accessibility [
    "The text field is a combobox. Screen readers hear the option that Tab would take.",
    "A tag is a menu button that says what it is, for instance “Trigger: an order ships”."
  ]

  def init(socket) do
    assign(socket,
      options: @options,
      logo: "When {waves}, {mail} ",
      blank: %{value: "", enabled: nil}
    )
  end

  def handle_event("write", %{"value" => value}, socket),
    do: {:noreply, play(socket, :rule, [{0, value: value, writing: false}])}

  def handle_event("toggle", %{"enabled" => enabled}, socket),
    do: {:noreply, play(socket, :rule, [{0, writing: false, enabled: enabled}])}

  def handle_event("logo", %{"value" => value}, socket),
    do: {:noreply, assign(socket, logo: value)}

  def handle_event("blank", %{"value" => value}, socket),
    do: {:noreply, update(socket, :blank, &%{&1 | value: value})}

  def handle_event("blank-toggle", %{"enabled" => enabled}, socket),
    do: {:noreply, update(socket, :blank, &%{&1 | enabled: enabled})}

  # It needs something that starts it and something to do.
  defp ready?(value) do
    kinds = for %{id: id, kind: kind} <- @options, value =~ "{#{id}}", do: kind
    "trigger" in kinds and "action" in kinds
  end

  # One letter after the other. Without letters, the sentence as it is after a tag.
  defp write(frames, before, "", wait), do: frames ++ [{wait, value: before}]

  defp write(frames, before, text, wait) do
    frames ++
      for i <- 1..String.length(text) do
        {if(i == 1, do: wait, else: 65), value: before <> String.slice(text, 0, i)}
      end
  end
end
