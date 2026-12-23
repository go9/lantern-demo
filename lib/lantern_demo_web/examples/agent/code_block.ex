defmodule LanternDemoWeb.Examples.Agent.CodeBlock do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @before """
  export async function churnBatch() {
    const flavor = await getFlavor("pistachio");
    const base = await dairy.fetch({ flavor });
    await freezer.store(base, { temp: "-14C" });
    return base.gallons;
  }
  """
  @code """
  export async function churnBatch() {
    const flavor = await getFlavor("pistachio");
    const base = await dairy.fetch({ flavor });
    await freezer.store(base, { temp: "-16C" });
    if (!base.approved) return null;
    return base.gallons;
  }
  """
  @keywords ~w(export async function const await if return null)

  example :code, "Code", "Line numbers and a copy button. Long lines wrap.", ~S"""
  <.code_block id="churn" filename="churn.ts" code={@code.text} highlight={&tokens/1} />
  """

  script(
    :code,
    for(
      n <- 1..7,
      do:
        {if(n > 1, do: 260, else: 0),
         text: @code |> String.split("\n") |> Enum.take(n) |> Enum.join("\n")}
    )
  )

  example :diff, "Diff", "Give it the code before and after. Changed words stand out.", ~S"""
  <.code_block id="churn-diff" filename="churn.ts" old={@before} code={@now} highlight={&tokens/1} />
  """

  example :plain, "Without colors", "Without a highlight function it is plain text.", ~S"""
  <.code_block filename="deploy.sh" code={@script} />
  """

  example :folded,
          "Folded, and as a file",
          "Start folded when it is long. Download saves it under its name.",
          ~S"""
          <.code_block id="notes" filename="notes.txt" code={@notes} numbers={false} download open={false} />
          """

  @accessibility [
    "Line numbers are not text, so nobody copies them along.",
    "Screen readers hear “Added” or “Removed” before a changed line."
  ]

  def init(socket),
    do:
      assign(socket,
        before: @before,
        now: @code,
        notes: Enum.map_join(1..24, "\n", &"#{&1}. Call customer #{&1 * 7} back."),
        script: "mix assets.deploy\nmix release --overwrite"
      )

  @doc "A very small lexer. In your app use one from Makeup."
  def tokens(code) do
    for [text] <- Regex.scan(~r/"[^"]*"|\d+|\w+(?=\()|\w+|\s+|./u, code) do
      type =
        cond do
          text =~ ~r/^["\d]/ -> :string
          text in @keywords -> :keyword
          code =~ "#{text}(" and text =~ ~r/^\w/ -> :name_function
          true -> :text
        end

      {type, %{}, text}
    end
  end
end
