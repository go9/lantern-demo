defmodule LanternDemoWeb.Examples.Popover do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :form, "A small form", "It stays open while people work in it.", ~S"""
  <.popover id="columns">
    <.button><.icon name="view-columns" /> Columns ({length(@columns)})</.button>
    <:content>
      <form id="columns-form" phx-change="columns" style="padding: 8px 12px">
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

  example :info, "More about something", "Details that do not need a page of their own.", ~S"""
  <.popover id="usage">
    <.button>Usage</.button>
    <:content>
      <div style="padding: 8px 12px">
        <.stack gap="sm">
          <span>8,200 of 10,000 requests</span>
          <.progress label="Requests" value={82} color="warning" size="sm" />
        </.stack>
      </div>
    </:content>
  </.popover>
  """

  example :news,
          "Notifications",
          "Rows with a link, a dot for what is new, and a button to dismiss it.",
          ~S"""
          <.popover id="news">
            <.button size="icon" variant="ghost" label="Notifications" count={length(@news)}>
              <.icon name="inbox" />
            </.button>
            <:content>
              <.list_rows label="Notifications" size="sm">
                <.list_row
                  :for={{title, line, time} <- @news}
                  title={title}
                  description={line}
                  patch={"/components/popover?news=#{title}"}
                >
                  <:leading><.status_dot color="info" label="New" /></:leading>
                  <:trailing>{time}</:trailing>
                  <:actions>
                    <.button
                      size="icon-xs"
                      variant="ghost"
                      label={"Dismiss #{title}"}
                      phx-click="dismiss"
                      phx-value-title={title}
                    >
                      <.icon name="x-mark" />
                    </.button>
                  </:actions>
                </.list_row>
                <:empty>Nothing new.</:empty>
              </.list_rows>
            </:content>
          </.popover>
          """

  example :manage,
          "A list to change",
          "What is chosen, and a field to add more.",
          ~S"""
          <.popover id="skills">
            <.button size="xs"><.icon name="bookmark" /> {length(@labels)} labels</.button>
            <:content>
              <.list_rows label="Labels" size="sm">
                <.list_row :for={label <- @labels} title={label}>
                  <:actions>
                    <.button
                      size="icon-xs"
                      variant="ghost"
                      label={"Remove #{label}"}
                      phx-click="unlabel"
                      phx-value-label={label}
                    >
                      <.icon name="x-mark" />
                    </.button>
                  </:actions>
                </.list_row>
                <:empty>No labels yet.</:empty>
              </.list_rows>
              <.search id="add-label" label="Add a label" placeholder="Add a label" on_select="label">
                <:result :for={label <- ~w(Bug Design Docs Urgent) -- @labels} value={label}>{label}</:result>
              </.search>
            </:content>
          </.popover>
          """

  example :placement, "Placement", "It flips by itself when there is no room.", ~S"""
  <.popover
    :for={side <- ~w(bottom-start bottom-end top-start top-end)}
    id={"at-#{side}"}
    placement={side}
  >
    <.button>{side}</.button>
    <:content>
      <p style="padding: 8px 12px">Opens at {side}.</p>
    </:content>
  </.popover>
  """

  @keyboard [{["Enter"], "Open or close it."}, {["Esc"], "Close it and return to the button."}]

  def init(socket),
    do:
      assign(socket,
        columns: ~w(Customer Total),
        labels: ~w(Bug Docs),
        news: [{"Export is ready", "Orders, December", "2m"}, {"Tom joined", "Kitchen", "1h"}]
      )

  def handle_event("dismiss", %{"title" => title}, socket),
    do: {:noreply, update(socket, :news, &List.keydelete(&1, title, 0))}

  def handle_event("unlabel", %{"label" => label}, socket),
    do: {:noreply, update(socket, :labels, &List.delete(&1, label))}

  def handle_event("label", %{"value" => label}, socket),
    do: {:noreply, update(socket, :labels, &Enum.uniq(&1 ++ [label]))}

  def handle_event("columns", params, socket),
    do:
      {:noreply,
       assign(socket, columns: Enum.filter(~w(Customer Status Total), &(params[&1] == "true")))}
end
