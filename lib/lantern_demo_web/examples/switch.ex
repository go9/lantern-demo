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
          "A new value from the server moves the switch. Disable it when a click would be refused.",
          ~S"""
          <.switch
            id="two-factor"
            name="two_factor"
            label="Require two-factor sign-in"
            description={"#{@asked} of 2 admins agreed"}
            checked={@asked >= 2}
            disabled={@asked < 2}
            phx-click="turn-off"
          />
          <.button size="sm" phx-click="agree" disabled={@asked >= 2}>Agree as an admin</.button>
          """

  example :reason, "Off, with a reason", "Say why people cannot change it.", ~S"""
  <.switch
    id="sso"
    name="sso"
    label="Single sign-on"
    checked
    disabled
    disabled_reason="Only owners can change this."
  />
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

  example :row,
          "With fields",
          "While it is on, the row shows the fields that belong to it.",
          ~S"""
          <form id="hours-form" phx-submit="hours">
            <.stack gap="sm">
              <.switch_row
                :for={{day, open} <- [{"Monday", true}, {"Saturday", true}, {"Sunday", false}]}
                id={"open-#{day}"}
                name={"open[#{day}]"}
                label={day}
                checked={open}
                off="Closed"
              >
                <.input type="time" name={"from[#{day}]"} value="09:00" aria-label="From" size="sm" />
                <.input type="time" name={"to[#{day}]"} value="17:00" aria-label="To" size="sm" />
              </.switch_row>
              <div><.button variant="solid">Save hours</.button></div>
            </.stack>
          </form>
          """

  @keyboard [{["Space"], "Turn the switch on or off."}]

  def init(socket), do: assign(socket, public: false, asked: 1)

  def handle_event("public", %{"public" => on}, socket),
    do: {:noreply, assign(socket, public: on == "true")}

  def handle_event("hours", %{"open" => open}, socket) do
    days = for {day, "true"} <- open, do: day
    {:noreply, LanternUI.send_toast(socket, :success, "Open on #{length(days)} days")}
  end

  def handle_event("agree", _params, socket), do: {:noreply, assign(socket, asked: 2)}

  def handle_event("turn-off", _params, socket), do: {:noreply, assign(socket, asked: 0)}
end
