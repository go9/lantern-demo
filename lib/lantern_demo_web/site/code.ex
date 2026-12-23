defmodule LanternDemoWeb.Site.Code do
  @moduledoc "Highlighted HEEx with a copy button."
  use Phoenix.Component
  import LanternUI.Components.Button

  alias LiveCode.Languages.HEEx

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
