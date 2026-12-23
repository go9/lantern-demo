defmodule LanternDemoWeb.Examples.Settings do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :page,
          "A page",
          "With tabs for separate areas. Read-only values fit in a section too.",
          ~S"""
          <.settings_page title="Workspace" subtitle="For everyone in Acme.">
            <:tabs>
              <.tabs_list active_tab={@tab} aria-label="Workspace settings">
                <:tab :for={tab <- ~w(General Billing)} name={tab} phx-click="tab">
                  {tab}
                </:tab>
              </.tabs_list>
            </:tabs>
            <.settings_section :if={@tab == "General"} title="Address" description="Used in links.">
              acme.example.com
            </.settings_section>
            <.settings_section
              :if={@tab == "Billing"}
              title="Plan"
              description="Billed on the first of the month."
            >
              Team, 12 seats
              <:actions><.button phx-click="change-plan">Change the plan</.button></:actions>
            </.settings_section>
          </.settings_page>
          """

  example :form,
          "One form",
          "Save stays off until something changes, and each form saves on its own.",
          ~S"""
          <.settings_form
            for={@profile}
            id="profile"
            title="Profile"
            description="Your name on tickets and comments."
            dirty={@dirty}
            phx-change="edit"
            phx-submit="save"
          >
            <.input field={@profile[:name]} label="Name" />
          </.settings_form>
          """

  example :danger,
          "Danger zone",
          "Put what cannot be undone at the bottom, and say what it does.",
          ~S"""
          <.danger_zone>
            <.danger_zone_item title="Archive the project" description="People can still read it.">
              <:action>
                <.button phx-click="archive">{if @archived, do: "Restore", else: "Archive"}</.button>
              </:action>
            </.danger_zone_item>
            <.danger_zone_item title="Delete the project" description="Its tickets are gone for good.">
              <:action>
                <.button variant="solid" color="danger" phx-click={LanternUI.open_dialog("delete-project")}>Delete</.button>
              </:action>
            </.danger_zone_item>
          </.danger_zone>
          <.alert_dialog id="delete-project">
            <:title>Delete Website?</:title>
            <:description>Its 12 tickets are deleted too.</:description>
            <:cancel>
              <.button phx-click={LanternUI.close_dialog("delete-project")}>Keep it</.button>
            </:cancel>
            <:action><.button variant="solid" color="danger" phx-click="delete">Delete</.button></:action>
          </.alert_dialog>
          """

  example :areas,
          "Separate areas",
          "A list of areas beside the panel, for when there are too many for one page.",
          ~S"""
          <.settings_page layout="stacked" title="Project">
            <:nav :for={area <- ~w(General Members)} patch={"/components/settings?area=#{area}"} active={area == @area}>
              {area}
            </:nav>
            <.settings_section title={@area} description="Changes apply to the whole project.">
              {if @area == "General", do: "Website, created in March.", else: "Priya, Tom and 10 more."}
            </.settings_section>
          </.settings_page>
          """

  def init(socket),
    do:
      assign(socket, dirty: false, archived: false, tab: "General", saved: "Priya Shah")
      |> profile("Priya Shah")

  def params(params, socket),
    do: assign(socket, area: if(params["area"] == "Members", do: "Members", else: "General"))

  def handle_event("edit", %{"profile" => %{"name" => name}}, socket),
    do: {:noreply, socket |> profile(name) |> assign(dirty: name != socket.assigns.saved)}

  def handle_event("save", %{"profile" => %{"name" => name}}, socket),
    do:
      {:noreply,
       socket
       |> profile(name)
       |> assign(dirty: false, saved: name)
       |> LanternUI.send_toast(:success, "Saved.")}

  def handle_event("archive", _params, socket), do: {:noreply, update(socket, :archived, &(!&1))}
  def handle_event("tab", %{"tab" => tab}, socket), do: {:noreply, assign(socket, tab: tab)}

  def handle_event("delete", _params, socket),
    do:
      {:noreply,
       socket
       |> LanternUI.close_dialog("delete-project")
       |> LanternUI.send_toast(:info, "This is where the project goes away.")}

  defp profile(socket, name),
    do: assign(socket, profile: to_form(%{"name" => name}, as: :profile))
end
