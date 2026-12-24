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
      <div :for={{language, source} <- @code} class="example" style="border-top: 0;">
        <Code.code id={"recipe-#{language}"} source={source} language={language} />
      </div>
    </section>
    """
  end

  attr :template, :map, required: true
  attr :template_form, :any, required: true
  attr :version, :map, required: true
  attr :versions, :list, required: true

  def editor(assigns) do
    ~H"""
    <.page_shell
      id="template-page"
      title={@template.name}
      breadcrumbs={[%{label: "Templates", navigate: "/blocks/list"}]}
    >
      <.form for={@template_form} id="template-form" phx-change="validate_template" phx-submit="save_template">
        <.detail_layout>
          <div id="editor" style="scroll-margin-top: 8rem;">
            <.textarea
              field={@template_form[:text]}
              name={@version && "version"}
              value={@version && @version.text}
              label={if @version, do: "Version #{@version.number}, only to read", else: "Text"}
              readonly={@version != nil}
              draft={if !@version, do: "template-welcome-#{hd(@versions).number}"}
              rows={16}
              max_rows={1000}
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
              <.button
                variant="solid"
                data-confirm={
                  @version && @template_form[:text].value != hd(@versions).text &&
                    "This replaces what you have not saved. Go on?"
                }
              >
                {if @version, do: "Use version #{@version.number}", else: "Save"}
              </.button>
            </.page_section>
            <.navlist heading="Versions">
              <.navlink patch="/blocks/editor#editor" active={!@version}>Your text</.navlink>
              <.navlink
                :for={version <- @versions}
                patch={"/blocks/editor?version=#{version.number}#editor"}
                active={version == @version}
              >
                Version {version.number}
                <.relative_time datetime={version.saved_at} format="date" />
              </.navlink>
            </.navlist>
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
          <.side_panel_section>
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
