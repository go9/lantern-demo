defmodule LanternDemoWeb.Site.Example do
  @moduledoc """
  The examples of one component. The code a page shows is the code that runs:

      defmodule LanternDemoWeb.Examples.Badge do
        use LanternDemoWeb.Site.Example, stage: "row"

        example :colors, "Colors", "Color says how good or bad it is.", ~S\"""
        <.badge color="success">Paid</.badge>
        \"""
      end

  A module may define `init/1` for its state, `params/2` for the address and `handle_event/3`.
  An event it does not handle is answered with a toast, so every demo button does something.
  `framed` names the examples that need a window of their own.
  `stage` is `"block"`, `"row"` for small things side by side, or `"narrow"` for form fields.
  """

  defmacro __using__(opts) do
    quote do
      use Phoenix.Component
      use LanternUI
      import LanternDemoWeb.Site.Example, only: [example: 4]
      alias Phoenix.LiveView.JS

      Module.register_attribute(__MODULE__, :examples, accumulate: true)
      @before_compile LanternDemoWeb.Site.Example
      @keyboard []
      @accessibility []

      def stage, do: unquote(opts[:stage] || "block")
      def framed, do: unquote(opts[:framed] || [])
      def init(socket), do: socket
      def params(_params, socket), do: socket
      defoverridable init: 1, params: 2
    end
  end

  defmacro example(name, title, about, {:sigil_S, meta, [{:<<>>, _, [source]}, _]}) do
    template = {:sigil_H, meta, [{:<<>>, meta, [source]}, []]}

    quote do
      @examples %{
        name: unquote(name),
        title: unquote(title),
        about: unquote(about),
        source: unquote(format(source))
      }
      def example(unquote(name), var!(assigns)), do: unquote(template)
    end
  end

  @doc "The template as `mix format` writes it."
  def format(source),
    do: source |> Phoenix.LiveView.HTMLFormatter.format([]) |> String.trim()

  defmacro __before_compile__(_env) do
    quote do
      def examples, do: Enum.reverse(@examples)
      def keyboard, do: @keyboard
      def accessibility, do: @accessibility

      def handle_event(event, _params, socket),
        do: {:noreply, LanternUI.send_toast(socket, :info, ~s(The server got "#{event}".))}
    end
  end
end
