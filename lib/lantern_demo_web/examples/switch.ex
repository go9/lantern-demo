defmodule LanternDemoWeb.Examples.Switch do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :setting,
          "A setting",
          "A switch acts at once. Use a checkbox when there is a Save button.",
          ~S"""
          <form id="public-form" phx-change="public">
            <.switch
              id="public"
              name="public"
              label="Public status page"
              description={
                if @public, do: "Anyone with the link can see it.", else: "Only your team can see it."
              }
              checked={@public}
            />
          </form>
          """

  example :server,
          "The server decides",
          "A new value from the server moves the switch. To refuse a click, the server moves it back.",
          ~S"""
          <.switch
            id="two-factor"
            name="two_factor"
            label="Require two-factor sign-in"
            description={"#{@asked} of 2 admins agreed"}
            checked={@asked >= 2}
            on_change="two-factor"
          />
          <.button size="sm" phx-click="agree" disabled={@asked >= 2}>Agree as an admin</.button>
          """

  example :sizes, "Sizes", "Small fits in a table row.", ~S"""
  <.stack gap="sm">
    <.switch
      :for={size <- ~w(sm md lg)}
      id={"size-#{size}"}
      name={size}
      label={size}
      size={size}
      checked
    />
  </.stack>
  """

  @keyboard [{["Space"], "Turn the switch on or off."}]

  def init(socket), do: assign(socket, public: false, asked: 1)

  def handle_event("public", %{"public" => on}, socket),
    do: {:noreply, assign(socket, public: on == "true")}

  def handle_event("agree", _params, socket), do: {:noreply, assign(socket, asked: 2)}

  def handle_event("two-factor", %{"id" => id}, %{assigns: %{asked: asked}} = socket)
      when asked < 2 do
    {:noreply,
     socket
     |> Phoenix.LiveView.push_event("lantern:switch:set-checked", %{id: id, checked: false})
     |> LanternUI.send_toast(:warning, "One more admin has to agree.")}
  end

  def handle_event("two-factor", _params, socket), do: {:noreply, assign(socket, asked: 0)}
end
