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

  A `script` plays an example from the server and gives it a Replay button. Each frame waits
  some milliseconds and then changes `@name`, a map with the name of the example:

      example :reply, "Reply", "It types while the answer comes in.", ~S\"""
      <.shimmer :if={@reply.busy}>{@reply.text}</.shimmer>
      \"""

      script :reply, [{0, busy: true, text: "Reading"}, {800, text: "Writing"}, {600, busy: false}]

  `play/3` goes on from an event, for instance after the person has approved something:

      def handle_event("approve", _params, socket),
        do: {:noreply, play(socket, :reply, [{0, busy: true}, {900, busy: false}])}

  `stage` is `"block"`, `"row"` for small things side by side, or `"narrow"` for form fields.
  """

  import Phoenix.Component, only: [assign: 3]
  import Phoenix.LiveView

  defmacro __using__(opts) do
    quote do
      use Phoenix.Component
      use LanternUI
      use LanternUI.Agent
      import LanternDemoWeb.Site.Example, only: [example: 4, script: 2, play: 3]
      alias Phoenix.LiveView.JS

      Module.register_attribute(__MODULE__, :examples, accumulate: true)
      Module.register_attribute(__MODULE__, :scripts, accumulate: true)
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

  defmacro script(name, frames) do
    quote do
      @scripts unquote(name)
      def script(unquote(name)), do: unquote(frames)
    end
  end

  @doc "Starts the scripts of a page and answers its Replay buttons."
  def run(socket, examples) do
    socket =
      socket
      |> attach_hook(:play, :handle_info, &played/2)
      |> attach_hook(:replay, :handle_event, &replay(examples, &1, &2, &3))
      |> keep_files()

    Enum.reduce(examples.scripts(), socket, &play(&2, &1, examples.script(&1)))
  end

  # The uploader `Demo` in app.js only counts to 100: no file leaves the browser. That of the
  # sample with "Try again" stops halfway.
  defp keep_files(%{assigns: %{uploads: uploads}} = socket) do
    uploads =
      Map.new(uploads, fn
        {name, %Phoenix.LiveView.UploadConfig{} = config} ->
          meta = %{uploader: "Demo", fail: name == :backup}
          {name, %{config | external: fn _entry, socket -> {:ok, meta, socket} end}}

        other ->
          other
      end)

    put_in(socket.assigns.uploads, uploads)
  end

  defp keep_files(socket), do: socket

  @doc "Plays frames on what `@name` is now. What was still playing there stops."
  def play(socket, name, [{0, change} | frames]) do
    now = Map.merge(socket.assigns[name] || %{}, Map.new(change))
    socket |> assign(name, now) |> play(name, frames)
  end

  def play(socket, name, [{ms, change} | frames]),
    do: later(socket, name, ms, [{0, change} | frames])

  def play(socket, name, []),
    do: put_private(socket, :runs, Map.put(socket.private[:runs] || %{}, name, nil))

  defp later(socket, name, ms, frames) do
    run = make_ref()
    if connected?(socket), do: Process.send_after(self(), {:play, name, run, frames}, ms)
    put_private(socket, :runs, Map.put(socket.private[:runs] || %{}, name, run))
  end

  defp played({:play, name, run, frames}, socket) do
    if socket.private.runs[name] == run,
      do: {:halt, play(socket, name, frames)},
      else: {:halt, socket}
  end

  defp played(_message, socket), do: {:cont, socket}

  # Without a value the page takes the example away, so that it starts as if it were new.
  defp replay(examples, "replay", %{"example" => example}, socket) do
    name = Enum.find(examples.scripts(), &(to_string(&1) == example))
    {:halt, socket |> assign(name, nil) |> later(name, 0, examples.script(name))}
  end

  defp replay(_examples, _event, _params, socket), do: {:cont, socket}

  @doc "The template as `mix format` writes it."
  def format(source),
    do: source |> Phoenix.LiveView.HTMLFormatter.format([]) |> String.trim()

  defmacro __before_compile__(env) do
    quote do
      def source, do: unquote(File.read!(env.file))
      def examples, do: Enum.reverse(@examples)
      def scripts, do: @scripts
      def keyboard, do: @keyboard
      def accessibility, do: @accessibility

      def handle_event(event, _params, socket),
        do: {:noreply, LanternUI.send_toast(socket, :info, ~s(The server got "#{event}".))}
    end
  end
end
