defmodule LanternDemoWeb.Examples.Editable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :title,
          "A title",
          "Press it, type, and press Enter. Escape puts the old title back. An empty title is refused.",
          ~S"""
          <.editable
            id="edit-title"
            tag="h3"
            style="font-size: 1.5rem; font-weight: 600"
            value={@title}
            label="Title"
            on_save="rename"
            error={@title_error}
          />
          """

  example :number, "A number", "People type a number and read a sentence.", ~S"""
  <.editable
    id="edit-budget"
    type="number"
    min="0"
    value={@budget}
    label="Budget in dollars"
    on_save="budget"
  >
    ${@budget} a month
  </.editable>
  """

  example :empty, "Nothing yet", "Say what people can add.", ~S"""
  <.editable id="edit-owner" value={@owner} label="Owner" placeholder="Add an owner" on_save="owner" />
  """

  @keyboard [
    {["Enter"], "On the text: edit it. In the field: save."},
    {["Esc"], "Put the old text back."}
  ]
  @accessibility [
    "The text is a button with a hint that it can be edited. The field has the name of `label`.",
    "Leaving the field saves. An error is read out, and the field stays open."
  ]

  def init(socket),
    do: assign(socket, title: "Autumn catalog", title_error: nil, budget: 250, owner: nil)

  def handle_event("rename", %{"value" => title}, socket) do
    if String.trim(title) == "",
      do: {:noreply, assign(socket, title_error: "Give it a title.")},
      else: {:noreply, assign(socket, title: title, title_error: nil)}
  end

  def handle_event("budget", %{"value" => budget}, socket),
    do: {:noreply, assign(socket, budget: budget)}

  def handle_event("owner", %{"value" => owner}, socket),
    do: {:noreply, assign(socket, owner: owner)}
end
