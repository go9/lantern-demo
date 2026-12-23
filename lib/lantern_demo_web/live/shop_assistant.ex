defmodule LanternDemoWeb.ShopAssistant do
  @moduledoc """
  Plays the model for `ChatLive`: three answers about a bike shop that does not exist.

  In your app, call a model here. `answer/2` and `go_on/2` run in a task of their own and hand
  over each thing as soon as there is one, with `emit`:

      emit.(:steps, "Compares the days")
      emit.(:tools, %{label: "Read", target: "sales", output: "Sat  $1,284"})
      emit.(:charts, %{label: "Sales per day", labels: ["Fri", "Sat"], values: [640, 1284]})
      emit.(:text, "**Satur")
      emit.(:sources, "Till report")
      emit.(:follow_ups, "What should I reorder today?")

  Text is Markdown, in pieces of any size. They return `:done`, or `{:ask, ask}` when a person
  has to decide, with the attributes of `agent_ask/1`. No process waits for the decision: it
  starts a new run with `go_on/2`.
  """

  @best_day "Which day sold best last week?"
  @reorder "What should I reorder today?"
  @refund "Can you refund order 2318?"
  @questions [@best_day, @reorder, @refund]

  @days ~w(Mon Tue Wed Thu Fri Sat Sun)
  @sales [312, 268, 405, 391, 640, 1284, 580]

  # The tests do not wait for the pauses.
  @pace if Mix.env() == :test, do: 0.02, else: 1

  @doc "The first message. After a lost connection it says where the others are."
  def hello(lost?) do
    text =
      if lost?,
        do: "The connection was lost, and this example keeps no messages. Ask again:",
        else:
          "I know a bike shop that does not exist. A script plays the model: it has three answers."

    [text: text, follow_ups: @questions]
  end

  def answer(text, emit) do
    question = Enum.find(@questions, &(plain(&1) == plain(text)))
    done = play(question, emit)
    if done == :done, do: for(q <- @questions, q != question, do: emit.(:follow_ups, q))
    done
  end

  defp plain(text),
    do: text |> String.downcase() |> String.replace(~r/[^\w]+/u, " ") |> String.trim()

  defp play(@best_day, emit) do
    think(emit, "Finds last week in the till report")

    use_tool(emit, "Read", "sales, by day", """
    Mon    $312
    Tue    $268
    Wed    $405
    Thu    $391
    Fri    $640
    Sat  $1,284
    Sun    $580
    """)

    think(emit, "Compares the days")
    emit.(:charts, %{label: "Sales per day", labels: @days, values: @sales})

    say(emit, """
    **Saturday**, with $1,284. That is a third of the week's $3,880.

    Tuesday was the quietest day, with $268. If the workshop has to close for a day, that one \
    costs the least.
    """)

    emit.(:sources, "Till report, last week")
    :done
  end

  defp play(@reorder, emit) do
    think(emit, "Counts what is on the shelf")

    use_tool(emit, "Read", "stock", """
    inner tube 28"    6
    brake pads        9
    chain, 9 speed    4
    """)

    think(emit, "Works out how long it lasts")
    use_tool(emit, "Read", "supplier", "delivery: 4 days")

    say(emit, """
    **Inner tubes**, today. They last 3 days, and a delivery takes 4.

    | Part | Left | Sold a week | Lasts |
    |------|-----:|------------:|------:|
    | Inner tube 28" | 6 | 14 | 3 days |
    | Brake pads | 9 | 10 | 6 days |
    | Chain, 9 speed | 4 | 3 | 9 days |

    Brake pads can wait until tomorrow, and the chain until next week.
    """)

    emit.(:sources, "Stock list")
    emit.(:sources, "Supplier's delivery times")
    :done
  end

  defp play(@refund, emit) do
    think(emit, "Looks up the order")

    use_tool(emit, "Read", "order 2318", """
    front light   $38.00
    delivered     6 days ago
    note          "The glass is cracked."
    """)

    think(emit, "Checks the rules for returns")
    say(emit, "The light came with cracked glass, and damaged goods can go back for 30 days.")

    {:ask,
     %{
       title: "Refund $38.00 for order 2318?",
       type: "choice",
       options: [{"Refund $38.00", "all"}, {"Refund nothing", "nothing"}],
       recommended: "all",
       other: "Another amount, up to $38"
     }}
  end

  defp play(nil, emit) do
    say(
      emit,
      "I have no answer to that. A script plays the model here, and it knows three questions:"
    )

    :done
  end

  @doc "What the person decided, for `go_on/2`, or `nil`, and the question as it looks now."
  def decide(ask, params) do
    case amount(params) do
      nil -> {nil, Map.put(ask, :error, "Write an amount from $0.01 to $38.")}
      amount -> {amount, Map.merge(ask, %{state: "done", note: note(amount), error: nil})}
    end
  end

  defp note(amount),
    do: if(amount == 0, do: "Nothing refunded", else: "#{dollars(amount)} approved")

  defp amount(%{"answer" => "all"}), do: 38.0
  defp amount(%{"answer" => "nothing"}), do: 0.0

  # Never trust it: a person wrote this.
  defp amount(params) do
    case Float.parse(String.trim(params["answer_other"] || "", "$")) do
      {amount, ""} when amount >= 0.01 and amount <= 38 -> amount
      _ -> nil
    end
  end

  @doc "Goes on with what the person decided."
  def go_on(amount, emit) do
    if amount == 0 do
      say(emit, """
      Nothing was refunded, and order 2318 stays as it is. You could write to the customer:

      > Sorry about the cracked glass. We will send you a new light tomorrow, at no cost.
      """)
    else
      use_tool(emit, "Refund", "order 2318", "#{dollars(amount)} back to the card")

      rest = if amount < 38, do: " The shop keeps the other #{dollars(38 - amount)}."

      say(
        emit,
        "Done. **#{dollars(amount)}** is on its way back to the card and arrives within 5 days.#{rest}"
      )
    end

    for question <- @questions, question != @refund, do: emit.(:follow_ups, question)
    :done
  end

  defp dollars(amount), do: "$" <> :erlang.float_to_binary(amount, decimals: 2)

  defp think(emit, step) do
    emit.(:steps, step)
    pause(1100)
  end

  defp use_tool(emit, label, target, output) do
    emit.(:tools, %{label: label, target: target, output: String.trim_trailing(output)})
    pause(700)
  end

  defp say(emit, text) do
    for [piece] <- Regex.scan(~r/.{1,5}/su, String.trim(text)) do
      emit.(:text, piece)
      pause(25)
    end
  end

  defp pause(ms), do: Process.sleep(round(ms * @pace))
end
