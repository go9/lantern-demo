defmodule LanternDemoWeb.FrameLive do
  @moduledoc """
  One example on a page of its own. Component pages show it in an iframe when the component
  takes the whole window, like the app shell, or changes the whole page, like the theme.
  """
  use Phoenix.LiveView
  use LanternUI, only: [:toast]

  alias LanternDemoWeb.Site.Catalog

  def mount(%{"slug" => slug, "example" => name}, _session, socket) do
    examples = Catalog.get(slug).examples

    example =
      Enum.find(examples.framed(), &(to_string(&1) == name)) ||
        raise Phoenix.Router.NoRouteError, conn: %Plug.Conn{}, router: LanternDemoWeb.Router

    {:ok, socket |> assign(examples: examples, example: example) |> examples.init()}
  end

  def handle_event(event, params, socket),
    do: socket.assigns.examples.handle_event(event, params, socket)

  def render(assigns) do
    ~H"""
    <main class="framed">{@examples.example(@example, assigns)}</main>
    <.toast_group id="toasts" />
    """
  end
end
