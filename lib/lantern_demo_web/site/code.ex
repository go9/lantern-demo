defmodule LanternDemoWeb.Site.Code do
  @moduledoc "Highlighted HEEx or Elixir with a copy button."
  use Phoenix.Component
  import LanternUI.Components.Button

  alias LiveCode.Languages.HEEx

  attr :id, :string, required: true
  attr :source, :string, required: true
  attr :language, :string, default: "heex", values: ~w(heex elixir)

  def code(assigns) do
    source = String.trim(assigns.source)
    tokens = if assigns.language == "elixir", do: elixir(source), else: HEEx.tokenize(source)
    assigns = assign(assigns, :tokens, tokens)

    ~H"""
    <div class="code">
      <.copy id={@id} />
      <pre tabindex="0" aria-label="Code"><code id={@id}><span :for={token <- @tokens} class={"t-#{token.kind}"}>{token.text}</span></code></pre>
    </div>
    """
  end

  # Just enough to tell comments, strings and keywords from the rest. A template is HEEx.
  defp elixir(source) do
    parts =
      ~r/~H""".*?"""|""".*?"""|"(\\.|[^"\\])*"|#(?!{)[^\n]*|\b(defmodule|defp?|do|end|case|if|else|fn|for|use|alias|when|in)\b(?!:)/s
      |> Regex.split(source, include_captures: true)
      |> Enum.with_index()

    Enum.flat_map(parts, fn
      {"~H" <> _ = part, _} -> HEEx.tokenize(part)
      {"\"" <> _ = part, _} -> [%{kind: :string, text: part}]
      {"#" <> _ = part, _} -> [%{kind: :comment, text: part}]
      {part, i} -> [%{kind: if(rem(i, 2) == 1, do: :tag, else: :text), text: part}]
    end)
  end

  attr :id, :string, required: true, doc: "Id of the element whose text is copied."

  def copy(assigns) do
    ~H"""
    <.button size="sm" class="copy" data-copy={@id}>Copy</.button>
    """
  end
end
