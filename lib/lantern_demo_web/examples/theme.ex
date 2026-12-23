defmodule LanternDemoWeb.Examples.Theme do
  @moduledoc false
  use LanternDemoWeb.Site.Example, framed: [:accent, :density]

  example :accent,
          "Change tokens",
          "Put the theme in your layout once. The server sends new tokens with LanternUI.set_theme/2 and the browser remembers them.",
          ~S"""
          <.theme storage_key="accent-demo" />
          <.stack>
            <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
              <.button :for={name <- ~w(Blue Green)} phx-click="accent" phx-value-name={name}>{name}</.button>
              <.button variant="ghost" phx-click="reset">Reset</.button>
            </div>
            <.switch id="themed" name="themed" label="Uses the accent" checked />
            <.progress label="Uses the accent" value={60} />
          </.stack>
          """

  example :density,
          "Radius and density",
          "Rounder corners and more room, for all components at once.",
          ~S"""
          <.theme storage_key="density-demo" />
          <.stack>
            <div style="display: flex; flex-wrap: wrap; align-items: center; gap: 10px">
              <.button phx-click="roomy">Round and roomy</.button>
              <.button variant="ghost" phx-click="reset">Reset</.button>
            </div>
            <.input id="themed-name" name="name" label="Project name" value="Website" />
          </.stack>
          """

  example :preset,
          "Preset",
          "Set data-lantern-theme on any element to give that part the shadcn look.",
          ~S"""
          <div data-lantern-theme="shadcn">
            <.card title="Website">
              <:actions>
                <.badge color="accent">New</.badge>
              </:actions>
              <.button variant="solid" phx-click="open-project">Open</.button>
            </.card>
          </div>
          """

  def handle_event("accent", %{"name" => name}, socket) do
    hue = if name == "Blue", do: 255, else: 150

    {:noreply,
     LanternUI.set_theme(socket, %{
       light: %{accent: "oklch(0.5 0.15 #{hue})"},
       dark: %{accent: "oklch(0.72 0.15 #{hue})"}
     })}
  end

  def handle_event("roomy", _params, socket),
    do: {:noreply, LanternUI.set_theme(socket, %{radius: "1rem", density: "comfortable"})}

  def handle_event("reset", _params, socket), do: {:noreply, LanternUI.reset_theme(socket)}
end
