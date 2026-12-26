defmodule LanternDemoWeb.Examples.ListRow do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :links, "Tickets", "The whole row is one link. The open one is marked.", ~S"""
  <.list_row
    :for={{id, title, status, date} <- @tickets}
    identifier={"##{id}"}
    title={title}
    patch={"/components/list-row?ticket=#{id}"}
    selected={id == @ticket}
  >
    <:leading><.status_glyph status={status} /></:leading>
    <:trailing>{date}</:trailing>
  </.list_row>
  """

  example :people,
          "Two lines",
          "With phx-click the row is a button. The description helps to pick the right one.",
          ~S"""
          <.list_row
            :for={{name, email, initials} <- @people}
            title={name}
            description={email}
            selected={email == @person}
            phx-click="pick"
            phx-value-email={email}
          >
            <:leading><.avatar initials={initials} size="sm" /></:leading>
          </.list_row>
          """

  example :parent,
          "Parent, tags and long titles",
          "A row that only shows something has no target. A long title ends in …",
          ~S"""
          <.list_row
            parent="Billing"
            title="Retry failed refunds when the payment provider answers after the timeout"
          >
            <:meta>
              <.badge size="sm" variant="outline">api</.badge>
            </:meta>
            <:trailing>24 Dec</:trailing>
          </.list_row>
          """

  example :frame,
          "A list in a frame",
          "A row that opens can have a link and a button too. The rest is behind one line.",
          ~S"""
          <.list_rows label="Servers">
            <.list_row title="web-1" description="Frankfurt">
              <:trailing><.status_dot color="success">Running</.status_dot></:trailing>
            </.list_row>
            <.list_row
              id="web-2"
              title="web-2"
              description="Oslo"
              patch="/components/list-row?server=web-2"
            >
              <:trailing><.status_dot color="danger">Down</.status_dot></:trailing>
              <:actions>
                <.button size="xs" variant="ghost" phx-click={LanternUI.open("restart")}>Restart</.button>
              </:actions>
              <:content>The disk is full since 9:40. It restarts by itself when there is room.</:content>
            </.list_row>
            <.show_more label="Show 1 more" less_label="Show less">
              <.list_row title="web-3" description="Turin" inactive>
                <:trailing><.status_dot>Off</.status_dot></:trailing>
              </.list_row>
            </.show_more>
          </.list_rows>
          <.modal id="restart" title="Restart web-2?" size="sm">It takes about a minute.</.modal>
          """

  example :flush,
          "Without a frame",
          "The rows stand on the page. A row gets its fill under the pointer. Two columns where there is room.",
          ~S"""
          <.list_rows flush columns={2} label="Integrations">
            <.list_row
              :for={
                {name, text, icon} <- [
                  {"Database", "Read tables and views", "circle-stack"},
                  {"E-mail", "Send what your app writes", "inbox"},
                  {"Files", "Keep uploads and exports", "folder"},
                  {"Calendar", "Book and move meetings", "calendar"}
                ]
              }
              title={name}
              description={text}
              patch={"/components/list-row?open=#{name}"}
            >
              <:leading><.icon name={icon} /></:leading>
            </.list_row>
          </.list_rows>
          """

  example :choose,
          "Choose one",
          "Framed links with an initial and an arrow.",
          ~S"""
          <.list_rows label="Your teams">
            <.list_row
              :for={{team, role} <- [{"Bakery", "Manager"}, {"Kitchen", "Member"}]}
              title={team}
              description={role}
              patch={"/components/list-row?team=#{team}"}
            >
              <:leading><.avatar size="sm" shape="square" initials={String.first(team)} /></:leading>
              <:trailing><.icon name="chevron-right" /></:trailing>
            </.list_row>
          </.list_rows>
          """

  example :done,
          "How far it is",
          "A thin bar at the end of the row.",
          ~S"""
          <.list_row
            :for={{title, done, all} <- [{"New checkout", 3, 8}, {"Faster search", 5, 6}]}
            title={title}
            description={"#{done} of #{all} done"}
          >
            <:trailing>
              <.progress size="sm" label={title} value={done} max={all} style="width: 3.5rem" />
            </:trailing>
          </.list_row>
          """

  example :wrap,
          "Long titles",
          "With wrap a title goes on to the next line, so a phone shows all of it.",
          ~S"""
          <.list_rows label="Questions" wrap>
            <.list_row
              title="How often did the machine choose something else than the person on shift would have?"
              description="Counted since Monday, without the two hours in which the line stood still."
            >
              <:trailing>12%</:trailing>
            </.list_row>
            <.list_row title="How many boxes were packed twice?">
              <:trailing>3</:trailing>
            </.list_row>
          </.list_rows>
          """

  example :none, "An empty list", "The frame stays, with one line in it.", ~S"""
  <.list_rows label="Invites"><:empty>No open invites.</:empty></.list_rows>
  """

  def init(socket) do
    assign(socket,
      tickets: [
        {"241", "Export times out", "in_progress", "24 Dec"},
        {"240", "Invite by link", "todo", "22 Dec"},
        {"238", "Fix login redirect", "done", "19 Dec"}
      ],
      people: [{"Priya Shah", "priya@example.com", "PS"}, {"Tom Becker", "tom@example.com", "TB"}],
      person: "priya@example.com"
    )
  end

  def handle_event("pick", %{"email" => email}, socket),
    do: {:noreply, assign(socket, person: email)}

  def params(params, socket), do: assign(socket, ticket: params["ticket"] || "241")
end
