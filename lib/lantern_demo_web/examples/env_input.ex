defmodule LanternDemoWeb.Examples.EnvInput do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :paste,
          "A pasted file",
          "It lists the names, says which exist already, and which lines it cannot read. The values stay in the browser until you save.",
          ~S"""
          <form id="env-form" phx-submit="save">
            <.stack>
              <.env_input
                id="env"
                name="env"
                label="Variables"
                known={@known}
                placeholder={"PORT=4000\nDATABASE_URL=\"postgres://…\""}
              />
              <div><.button variant="solid">Save</.button></div>
            </.stack>
          </form>
          <p>There already: {Enum.join(@known, ", ")}</p>
          """

  example :one,
          "From the field for one name",
          "Paste several lines into the name, and the form changes to the field for many.",
          ~S"""
          <div id="one">
            <.input id="one-name" name="name" label="Name" placeholder="Paste a whole file here too" />
          </div>
          <div id="many" hidden>
            <.env_input
              id="many-env"
              name="many"
              label="Variables"
              paste_from="one-name"
              on_paste={Phoenix.LiveView.JS.show(to: "#many") |> Phoenix.LiveView.JS.hide(to: "#one")}
            />
          </div>
          """

  example :error, "With an error", "What the server says stands under the field.", ~S"""
  <.env_input
    id="env-error"
    name="env_error"
    label="Variables"
    rows={3}
    errors={["Only an owner can change these."]}
  />
  """

  @accessibility [
    "Screen readers hear how many names it found, and which lines it left out."
  ]

  def init(socket), do: assign(socket, known: ["PORT"])

  # `env` is a map of names and values. This page keeps only the names.
  def handle_event("save", params, socket) do
    names = params |> Map.get("env", %{}) |> Map.keys()

    {:noreply,
     socket
     |> update(:known, &Enum.uniq(&1 ++ names))
     |> LanternUI.clear_field("env")
     |> LanternUI.send_toast(:success, "Saved #{length(names)}")}
  end
end
