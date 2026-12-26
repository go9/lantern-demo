defmodule LanternDemoWeb.Examples.Settings do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :page,
          "A page",
          "With tabs for separate areas. Read-only values fit in a section too.",
          ~S"""
          <.settings_page title="Workspace" description="For everyone in Acme.">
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
          "Save stays off until something changes, and says “Saved” itself.",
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

  example :setting,
          "Settings that save by themselves",
          "Each row says “Saved”, or why not. A locked one says who can change it.",
          ~S"""
          <.setting
            for="digest"
            label="Weekly digest"
            description="Every Monday at 9."
            on_change="save-setting"
            saved={@saved_setting == "digest"}
          >
            <.switch id="digest" name="digest" checked={@settings["digest"] == "true"} />
          </.setting>
          <.setting
            for="reply_to"
            label="Reply-to address"
            on_change="save-setting"
            saved={@saved_setting == "reply_to"}
            error={@setting_errors["reply_to"]}
          >
            <.input id="reply_to" name="reply_to" value={@settings["reply_to"]} phx-debounce="blur" />
          </.setting>
          <.setting
            for="public"
            label="Public status page"
            on_change="save-setting"
            error={@setting_errors["public"]}
          >
            <.switch id="public" name="public" checked={@settings["public"] == "true"} />
          </.setting>
          <.setting
            for="sso"
            label="Single sign-on"
            on_change="save-setting"
            disabled
            disabled_reason="Only owners can change this."
          >
            <.switch id="sso" name="sso" checked />
          </.setting>
          """

  example :table,
          "As a table",
          "For settings that people mostly read. A form opens under its row.",
          ~S"""
          <.settings_table id="account">
            <.setting_row
              for="language"
              label="Language"
              on_change="save-setting"
              saved={@saved_setting == "language"}
            >
              <.select id="language" name="language" value={@settings["language"]} options={["English", "Deutsch", "Italiano"]} />
            </.setting_row>
            <.setting_row
              for="two_steps"
              label="Sign in with two steps"
              description="Others set it up at their next visit."
              on_change="save-setting"
              saved={@saved_setting == "two_steps"}
            >
              <.switch id="two_steps" name="two_steps" checked={@settings["two_steps"] == "true"} />
            </.setting_row>
            <.setting_row label="Storage">
              <.meter value={62} target={80} quiet label="Storage" value_text="62 of 100 GB, warns at 80" />
            </.setting_row>
            <.setting_row label="Password" saved={@saved_setting == "password"}>
              {@password_changed}
              <:actions><.button size="sm" phx-click="password">Change</.button></:actions>
              <:detail :if={@changing_password}>
                <.inline_form id="new-password" submit_label="Change password" on_submit="change-password" on_cancel="keep-password">
                  <.input name="password" type="password" value="" label="New password" autocomplete="new-password" />
                </.inline_form>
              </:detail>
            </.setting_row>
          </.settings_table>
          """

  example :undo, "What just happened", "One quiet line, with the way back.", ~S"""
  <.button :if={!@archived} phx-click="archive">Archive the project</.button>
  <.form_status saved={@archived && "Project archived."}>
    <.button size="xs" phx-click="archive">Undo</.button>
  </.form_status>
  """

  example :danger,
          "Danger zone",
          "Put what cannot be undone at the bottom, and say what it does.",
          ~S"""
          <.danger_zone>
            <.danger_zone_item title="Archive the project" description="People can still read it.">
              <:actions>
                <.button phx-click="archive">{if @archived, do: "Restore", else: "Archive"}</.button>
              </:actions>
            </.danger_zone_item>
            <.danger_zone_item title="Delete the project" description="Its tickets are gone for good.">
              <:actions>
                <.button variant="solid" color="danger" phx-click={LanternUI.open("delete-project")}>Delete</.button>
              </:actions>
            </.danger_zone_item>
          </.danger_zone>
          <.alert_dialog id="delete-project">
            <:title>Delete Website?</:title>
            <:description>Its 12 tickets are deleted too.</:description>
            <:cancel>
              <.button phx-click={LanternUI.close("delete-project")}>Keep it</.button>
            </:cancel>
            <:actions><.button variant="solid" color="danger" phx-click="delete">Delete</.button></:actions>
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
      assign(socket,
        dirty: false,
        archived: false,
        tab: "General",
        saved: "Priya Shah",
        settings: %{
          "digest" => "true",
          "reply_to" => "help@acme.test",
          "public" => "false",
          "language" => "English",
          "two_steps" => "false"
        },
        changing_password: false,
        password_changed: "Changed 3 months ago",
        saved_setting: nil,
        setting_errors: %{}
      )
      |> profile("Priya Shah")

  def params(params, socket),
    do: assign(socket, area: if(params["area"] == "Members", do: "Members", else: "General"))

  def handle_event("edit", %{"profile" => %{"name" => name}}, socket),
    do: {:noreply, socket |> profile(name) |> assign(dirty: name != socket.assigns.saved)}

  def handle_event("save", %{"profile" => %{"name" => name}}, socket),
    do: {:noreply, socket |> profile(name) |> assign(dirty: false, saved: name)}

  def handle_event("save-setting", %{"setting" => name} = params, socket) do
    case check(name, params[name]) do
      :ok ->
        settings = Map.put(socket.assigns.settings, name, params[name])
        {:noreply, assign(socket, settings: settings, saved_setting: name, setting_errors: %{})}

      {:error, message} ->
        socket = assign(socket, saved_setting: nil, setting_errors: %{name => message})
        # A switch goes back. In a text field, people correct what they wrote.
        {:noreply, if(name == "public", do: LanternUI.reset_field(socket, name), else: socket)}
    end
  end

  def handle_event("password", _params, socket),
    do: {:noreply, assign(socket, changing_password: true, saved_setting: nil)}

  def handle_event("keep-password", _params, socket),
    do: {:noreply, assign(socket, changing_password: false)}

  def handle_event("change-password", _params, socket),
    do:
      {:noreply,
       assign(socket,
         changing_password: false,
         password_changed: "Changed just now",
         saved_setting: "password"
       )}

  def handle_event("archive", _params, socket), do: {:noreply, update(socket, :archived, &(!&1))}
  def handle_event("tab", %{"tab" => tab}, socket), do: {:noreply, assign(socket, tab: tab)}

  def handle_event("delete", _params, socket),
    do:
      {:noreply,
       socket
       |> LanternUI.close("delete-project")
       |> LanternUI.send_toast(:info, "This is where the project goes away.")}

  defp check("public", "true"), do: {:error, "Not saved. Add a domain first."}

  defp check("reply_to", value),
    do: if(value =~ "@", do: :ok, else: {:error, "Not saved. This is not an email address."})

  defp check(_name, _value), do: :ok

  defp profile(socket, name),
    do: assign(socket, profile: to_form(%{"name" => name}, as: :profile))
end
