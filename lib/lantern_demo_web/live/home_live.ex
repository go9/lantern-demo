defmodule LanternDemoWeb.HomeLive do
  use Phoenix.LiveView
  use LanternUI

  import LanternDemoWeb.Site.Code
  import LanternDemoWeb.Site.Shell

  alias LanternDemoWeb.Examples.Harbour
  alias LanternDemoWeb.Site.Catalog

  @template Path.join(__DIR__, "../examples/harbour.html.heex")
  @external_resource @template
  @source File.read!(@template)

  def mount(_params, _session, socket), do: {:ok, assign(socket, source: @source)}

  def handle_params(params, _uri, socket), do: {:noreply, assign(socket, light: params["light"])}

  def render(assigns) do
    ~H"""
    <.shell current="/" nav={false}>
      <section class="intro">
        <h1>Phoenix LiveView components for software people work in all day</h1>
        <div class="install">
          <code id="install">{~S({:lantern_ui, "~> 0.10"})}</code>
          <.copy id="install" />
        </div>
      </section>

      <section class="show">
        <p>
          Six harbour lights run on batteries. Change a setting and the forecast is worked out again on the
          server, in Elixir.
        </p>
        <.live_component module={Harbour} id="harbour" light={@light} />
        <details>
          <summary>The template for this screen, {length(String.split(@source, "\n", trim: true))} lines</summary>
          <.code id="harbour-code" source={@source} />
        </details>
      </section>

      <section class="names" aria-labelledby="names">
        <h2 id="names">{length(Catalog.all())} components</h2>
        <ul>
          <li :for={c <- Catalog.all()}><.link {link_to(c.path)}>{c.name}</.link></li>
        </ul>
      </section>
    </.shell>
    """
  end
end
