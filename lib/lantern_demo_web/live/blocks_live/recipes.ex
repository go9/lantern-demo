defmodule LanternDemoWeb.BlocksLive.Recipes do
  @moduledoc """
  The two page recipes from lantern-ui's `docs/recipes.md` that need more than fixtures. The code
  under each is read from that file, so it is the recipe at the pinned commit.
  """
  use Phoenix.Component
  use LanternUI

  alias LanternDemoWeb.Site.Code
  alias Phoenix.LiveView.JS

  @docs Path.join(Mix.Project.deps_paths().lantern_ui, "docs/recipes.md")
  @external_resource @docs
  @code (for title <- ["Editor page", "Request log"], into: %{} do
           [_, section] = @docs |> File.read!() |> String.split("## #{title}\n")

           {title,
            for language <- ["heex", "elixir"] do
              [_, rest] = String.split(section, "```#{language}\n", parts: 2)
              {language, rest |> String.split("\n```") |> hd()}
            end}
         end)

  attr :title, :string, required: true

  def code(assigns) do
    assigns = assign(assigns, :code, @code[assigns.title])

    ~H"""
    <section style="margin-top: 3rem;">
      <h2 class="lui-page-section-title" style="margin-bottom: 0.75rem;">The code</h2>
      <div :for={{language, source} <- @code} class="example">
        <Code.code id={"recipe-#{language}"} source={source} language={language} />
      </div>
    </section>
    """
  end

  attr :template, :map, required: true
  attr :template_form, :any, required: true
  attr :version, :map, required: true
  attr :versions, :list, required: true
  attr :changed?, :boolean, required: true

  def editor(assigns) do
    ~H"""
    <.page_shell
      id="template-page"
      title={@template.name}
      breadcrumbs={[%{label: "Templates", navigate: "/blocks/list"}]}
    >
      <.form for={@template_form} id="template-form" phx-change="validate_template" phx-submit="save_template">
        <.detail_layout>
          <.alert
            :if={@version}
            id={"version-#{@version.number}"}
            color="info"
            phx-mounted={JS.focus(to: "#back-to-your-text")}
          >
            You are reading version {@version.number}.
            <:actions>
              <.button
                id="back-to-your-text"
                size="sm"
                phx-click={JS.focus(to: "#versions [aria-current]") |> JS.patch("/blocks/editor")}
              >
                Back to your text
              </.button>
              <.button
                size="sm"
                phx-click={JS.focus(to: "#versions [aria-current]") |> JS.push("restore")}
                phx-value-number={@version.number}
                data-confirm={@changed? && "This replaces what you have not saved. Go on?"}
              >
                Use this text
              </.button>
            </:actions>
          </.alert>
          <.textarea
            :if={@version}
            id="version-text"
            label="Text"
            value={@version.text}
            readonly
            rows={16}
            max_rows={1000}
          />
          <div hidden={@version != nil}>
            <.textarea
              field={@template_form[:text]}
              label="Text"
              rows={16}
              max_rows={1000}
              draft="template-welcome"
            />
          </div>
          <:rail>
            <.page_section id="settings" title="Settings">
              <.form_group>
                <.input field={@template_form[:subject]} label="Subject" />
                <.select
                  field={@template_form[:audience]}
                  label="Send to"
                  options={["New customers", "Everyone"]}
                />
              </.form_group>
              <.button variant="solid" disabled={!@changed? or @version != nil}>Save</.button>
            </.page_section>
            <.page_section id="versions" title="Versions">
              <.list_rows label="Versions">
                <.list_row
                  :for={version <- @versions}
                  title={"Version #{version.number}"}
                  patch={"/blocks/editor?version=#{version.number}"}
                  selected={version == (@version || hd(@versions))}
                >
                  <:trailing><.relative_time datetime={version.saved_at} format="short" /></:trailing>
                </.list_row>
              </.list_rows>
            </.page_section>
          </:rail>
        </.detail_layout>
      </.form>
    </.page_shell>
    """
  end

  attr :params, :map, required: true
  attr :requests, :list, required: true
  attr :request, :map, required: true
  attr :meta, :map, required: true
  attr :failed, :integer, required: true
  attr :open, :any, required: true
  attr :list_path, :string, required: true

  def request_log(assigns) do
    ~H"""
    <.page_shell id="requests-page" title="Requests">
      <div style="display: flex; gap: 1rem; height: 40rem; container-type: inline-size;">
        <.data_table
          id="requests"
          rows={@requests}
          meta={@meta}
          path="/blocks/requests"
          fill
          flush
          density="compact"
          search_field={:path}
          row_patch={@open}
          current_id={@request && @request.id}
          data-lantern-list-nav
        >
          <:tab label="All" />
          <:tab label="Failed" count={@failed} filters={[%{field: "failed", value: "true"}]} />
          <:col :let={request} label="Request" truncate>{request.method} {request.path}</:col>
          <:col :let={request} label="Status">
            <.badge color={if request.status < 400, do: "success", else: "danger"}>
              {request.status}
            </.badge>
          </:col>
          <:col :let={request} label="Duration" numeric hide_below="sm">{request.duration} ms</:col>
          <:col :let={request} label="Time" numeric>
            <.relative_time datetime={request.at} format="time" />
          </:col>
          <:empty>
            <.empty_state kind="no_match" title="No requests match">
              <:actions><.button patch="/blocks/requests">Clear filters</.button></:actions>
            </.empty_state>
          </:empty>
        </.data_table>
        <.side_panel
          id="request"
          open={@params["request"] != nil}
          on_close={JS.patch(@list_path)}
          aria-label="Request"
          style="width: 26rem;"
        >
          <.side_panel_section :if={@params["request"]}>
            <.page_section title={
              if @request,
                do: "#{@request.method} #{@request.path}",
                else: "This request is not in the log any more"
            }>
              <:actions>
                <.button
                  size="icon-sm"
                  variant="ghost"
                  label="Close"
                  patch={@list_path}
                >
                  <.icon name="x-mark" />
                </.button>
              </:actions>
              <.description_list :if={@request} layout="dense">
                <:item label="Status">{@request.status}</:item>
                <:item label="Time"><.relative_time datetime={@request.at} format="full" /></:item>
                <:item label="Duration">{@request.duration} ms</:item>
                <:item label="Request ID">{@request.id}</:item>
                <:item label="Key">{@request.key}</:item>
              </.description_list>
            </.page_section>
          </.side_panel_section>
          <.log_view :if={@request} id={"response-#{@request.id}"} label="Response" wrap copy>
            <.log_line :for={line <- @request.response} text={line} />
            <:empty>No content</:empty>
          </.log_view>
        </.side_panel>
      </div>
    </.page_shell>
    """
  end
end
