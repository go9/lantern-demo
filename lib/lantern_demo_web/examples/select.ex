defmodule LanternDemoWeb.Examples.Select do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :single, "One option", "It behaves like any field in a form.", ~S"""
  <form id="role-form" phx-change="role">
    <.select
      id="role"
      name="role"
      label="Role"
      value={@role}
      options={[{"Admin", "admin"}, {"Member", "member"}, {"Viewer", "viewer"}]}
      help_text={@help}
    />
  </form>
  """

  example :searchable,
          "Long lists",
          "Turn on search when people have to look for their option.",
          ~S"""
          <.select
            id="country"
            name="country"
            label="Country"
            placeholder="Choose a country"
            options={
              ~w(Austria Belgium Canada Denmark Finland France Germany Ireland Italy Japan Norway Spain Sweden)
            }
            searchable
            clearable
          />
          """

  example :multiple,
          "Several options",
          "The list stays open and the button shows how many are chosen.",
          ~S"""
          <form id="notify-form" phx-change="notify">
            <.select
              id="notify"
              name="notify"
              label="Tell me about"
              value={@notify}
              options={~w(Orders Refunds Deploys Tickets)}
              multiple
            />
          </form>
          <p>{if @notify == [], do: "Nothing chosen.", else: Enum.join(@notify, ", ")}</p>
          """

  example :native, "Native", "The browser's own list. Good on phones and in dense tables.", ~S"""
  <.select
    id="per-page"
    name="per_page"
    label="Rows per page"
    value="25"
    options={[10, 25, 50]}
    native
  />
  """

  @keyboard [
    {["Enter"], "Open the list. With search, choose the marked option."},
    {["↓"], "With search, go to the next option."},
    {["Esc"], "Close the list without a change."}
  ]

  def init(socket),
    do: assign(socket, role: "member", help: help("member"), notify: ["Orders", "Refunds"])

  def handle_event("role", %{"role" => role}, socket),
    do: {:noreply, assign(socket, role: role, help: help(role))}

  def handle_event("notify", params, socket),
    do:
      {:noreply,
       assign(socket,
         notify: params |> Map.get("notify", []) |> List.wrap() |> Enum.reject(&(&1 == ""))
       )}

  defp help("admin"), do: "Can invite people and change the plan."
  defp help("member"), do: "Can create and edit projects."
  defp help(_), do: "Can look, but not change anything."
end
