defmodule LanternDemoWeb.Examples.Popover do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :info, "More about something", "Details that do not need a page of their own.", ~S"""
  <.popover id="usage">
    <.button>Usage</.button>
    <:content>
      <div class="pad">
        <.stack gap="sm">
          <span>8,200 of 10,000 requests</span>
          <.progress label="Requests" value={82} color="warning" size="sm" />
        </.stack>
      </div>
    </:content>
  </.popover>
  """

  example :form, "A small form", "It stays open while people work in it.", ~S"""
  <.popover id="columns">
    <.button><.icon name="view-columns" /> Columns ({length(@columns)})</.button>
    <:content>
      <form id="columns-form" phx-change="columns" class="pad">
        <.stack gap="sm">
          <.checkbox
            :for={c <- ~w(Customer Status Total)}
            id={"column-#{c}"}
            name={c}
            label={c}
            checked={c in @columns}
          />
        </.stack>
      </form>
    </:content>
  </.popover>
  <span>{Enum.join(@columns, ", ")}</span>
  """

  example :placement, "Placement", "It flips by itself when there is no room.", ~S"""
  <.popover
    :for={side <- ~w(bottom-start bottom-end top-start top-end)}
    id={"at-#{side}"}
    placement={side}
  >
    <.button>{side}</.button>
    <:content>
      <p class="pad">Opens at {side}.</p>
    </:content>
  </.popover>
  """

  @keyboard [{["Enter"], "Open or close it."}, {["Esc"], "Close it and return to the button."}]

  def init(socket), do: assign(socket, columns: ~w(Customer Total))

  def handle_event("columns", params, socket),
    do:
      {:noreply,
       assign(socket, columns: Enum.filter(~w(Customer Status Total), &(params[&1] == "true")))}
end
