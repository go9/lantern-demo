defmodule LanternDemoWeb.Site.Code do
  @moduledoc """
  Examples whose shown code is the code that runs. Each example is one `.html.heex` file:
  Phoenix compiles it into a function and the same file is highlighted for the page.

      use LanternDemoWeb.Site.Code, "button"
  """
  use Phoenix.Component
  import LanternUI.Components.Button

  alias LiveCode.Languages.HEEx

  defmacro __using__(dir) do
    root = Path.join(Path.dirname(__CALLER__.file), dir)

    sources =
      for file <- Path.wildcard(root <> "/*.html.heex"),
          do: {Path.basename(file, ".html.heex"), file}

    quote do
      use Phoenix.Component
      use LanternUI
      embed_templates(unquote(dir) <> "/*")

      for {_, file} <- unquote(sources), do: @external_resource(file)
      @sources Map.new(unquote(sources), fn {name, file} -> {name, File.read!(file)} end)
      def source(name), do: Map.fetch!(@sources, to_string(name))
    end
  end

  attr :id, :string, required: true
  attr :source, :string, required: true

  def code(assigns) do
    assigns = assign(assigns, :source, String.trim(assigns.source))

    ~H"""
    <div class="code">
      <.copy id={@id} />
      <pre tabindex="0" aria-label="Code"><code id={@id}><span :for={token <- HEEx.tokenize(@source)} class={"t-#{token.kind}"}>{token.text}</span></code></pre>
    </div>
    """
  end

  attr :id, :string, required: true, doc: "Id of the element whose text is copied."

  def copy(assigns) do
    ~H"""
    <.button size="sm" class="copy" data-copy={@id}>Copy</.button>
    """
  end
end
