defmodule LanternDemoWeb.Examples.Agent.StreamingText do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @lead "Pistachio is your fastest-growing flavor — sales are up 23% this month and margins beat vanilla by 8 points."
  @rest "Stone-fruit flavors are trending in the same range."
  @markdown """
  Order **40 cases** of cones by Friday. Two reasons:

  1. Cedar Farms closes for the holidays on the *24th*.
  2. `cone_stock` falls below the safety level on Monday.

  ```elixir
  Orders.create(supplier: "Cedar Farms", cases: 40)
  ```

  | Size | Left | Need |
  |------|-----:|-----:|
  | 12 cm | 310 | 900 |
  | 16 cm | 85 | 400 |

  Details are in the [price list](https://example.com/prices).
  """

  example :answer, "Answer", "Sources, actions and follow-ups come when the text is done.", ~S"""
  <.streaming_text
    id="answer"
    streaming={@answer.streaming}
    feedback={@answer[:feedback]}
    on_feedback="rate"
    on_retry="answer_again"
  >
    <p>
      {@answer.lead}
      <.citation :if={@answer.rest} href="https://scoops.example.com" image="/sites/scoop.svg" />
      {@answer.rest}
    </p>
    <:source title="Scoop Data" href="https://scoops.example.com" image="/sites/scoop.svg" />
    <:source title="Trends Index" href="https://trends.example.com" image="/sites/trends.svg" />
    <:source title="Market Basket" href="https://marketbasket.io" image="/sites/market.svg" />
    <:follow_up on_click="ask">Which flavors sell best in winter</:follow_up>
    <:follow_up on_click="ask">Compare gelato and soft serve margins</:follow_up>
  </.streaming_text>
  """

  script(:answer, answer())

  example :markdown,
          "Markdown",
          "Your app turns it into HTML. Bold text and code that are not finished yet are closed for now.",
          ~S"""
          <.streaming_text
            id="markdown"
            streaming={@markdown.streaming}
            copy_text={@markdown.text}
            on_retry="replay_markdown"
          >
            {@markdown.text
            |> MDEx.to_html!(
              auto_close: true,
              extension: [table: true],
              sanitize: Keyword.put(MDEx.Document.default_sanitize_options(), :rm_tags, ["img"])
            )
            |> Phoenix.HTML.raw()}
          </.streaming_text>
          """

  script(:markdown, markdown())

  example :files,
          "Files, cited by number",
          "A source that is a file has no icon. Its number is the one in the text.",
          ~S"""
          <.streaming_text id="files">
            <p>
              A new shop pays its first invoice after 30 days <.link href="#files">[1]</.link>. The freezer check comes
              every Monday <.link href="#files">[2]</.link>, and the doors open at ten <.link href="#files">[4]</.link>.
            </p>
            <:source number={1} title="Contract for shops.pdf" />
            <:source number={2} title="Freezer handbook.pdf" />
            <:source number={4} title="Opening hours" href="https://example.com/hours" />
          </.streaming_text>
          """

  example :edit,
          "Edit and send again",
          "Point at the message, change it and press Enter. The answer starts again.",
          ~S"""
          <.stack>
            <.sent_message id="question" text={@edit.question} on_edit="resend" />
            <.streaming_text id="edit-answer" streaming={@edit.streaming}>
              <p>{@edit.text}</p>
            </.streaming_text>
          </.stack>
          """

  script(:edit, reply("Which cones should we order?"))

  @keyboard [
    {["Tab"], "Goes through the links, the actions, the sources and the follow-ups."},
    {["Enter"], "Uses what has the focus. In an edited message it sends."},
    {["Shift", "Enter"], "Starts a new line in an edited message."},
    {["Escape"], "Gives up the change to a message."}
  ]
  @accessibility [
    "Screen readers hear when the agent starts to write and when the answer is ready, and not each word.",
    "The actions cannot be reached before they can be seen.",
    "With reduced motion the words appear as they arrive."
  ]

  def handle_event("rate", %{"feedback" => feedback}, socket) do
    feedback = if socket.assigns.answer[:feedback] != feedback, do: feedback
    {:noreply, play(socket, :answer, [{0, feedback: feedback}])}
  end

  def handle_event("answer_again", _params, socket),
    do: {:noreply, play(socket, :answer, answer())}

  def handle_event("replay_markdown", _params, socket),
    do: {:noreply, play(socket, :markdown, markdown())}

  def handle_event("resend", %{"text" => text}, socket),
    do: {:noreply, play(socket, :edit, reply(text))}

  defp answer do
    [{0, lead: nil, rest: nil, streaming: true, feedback: nil}] ++
      stream(@lead, &[lead: &1]) ++ stream(@rest, &[rest: &1]) ++ [{110, streaming: false}]
  end

  defp markdown do
    [{0, text: "", streaming: true}] ++ stream(@markdown, &[text: &1]) ++ [{90, streaming: false}]
  end

  defp reply(question) do
    text = "You asked: “#{question}” Waffle cones, 40 cases. They run out first."

    [{0, question: question, text: "", streaming: true}, {500, []}] ++
      stream(text, &[text: &1]) ++ [{110, streaming: false}]
  end

  # A model sends some characters at a time, and not whole words.
  defp stream(text, change) do
    for end_at <- 11..(String.length(text) + 10)//11,
        do: {110, change.(String.slice(text, 0, end_at))}
  end
end
