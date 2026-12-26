defmodule LanternDemoWeb.Examples.Table do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :basic, "Rows and columns", "For a short list that needs no sorting or paging.", ~S"""
  <.table>
    <.table_head>
      <:col>Service</:col>
      <:col>Version</:col>
      <:col>Status</:col>
    </.table_head>
    <.table_body>
      <.table_row :for={{service, version, color, status} <- @services}>
        <:cell>{service}</:cell>
        <:cell><code>{version}</code></:cell>
        <:cell>
          <.badge color={color}>{status}</.badge>
        </:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  example :selected, "Marked row", "Mark the row that the rest of the page is about.", ~S"""
  <.table>
    <.table_head>
      <:col>Region</:col>
      <:col>Response time</:col>
      <:col><span class="lui-sr-only">Action</span></:col>
    </.table_head>
    <.table_body>
      <.table_row
        :for={{region, time} <- [{"Frankfurt", "18 ms"}, {"Paris", "24 ms"}, {"London", "31 ms"}]}
        selected={region == @region}
      >
        <:cell>{region}</:cell>
        <:cell>{time}</:cell>
        <:cell>
          <.button size="xs" phx-click="region" phx-value-name={region} disabled={region == @region}>
            {if region == @region, do: "In use", else: "Use"}
          </.button>
        </:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  example :flush, "Without a frame", "The table stands on the page. The lines stay.", ~S"""
  <.table flush>
    <.table_head>
      <:col>Invoice</:col>
      <:col>Status</:col>
      <:col numeric>Total</:col>
    </.table_head>
    <.table_body>
      <.table_row :for={
        {id, status, total} <- [{"INV-104", "Open", "$420"}, {"INV-103", "Paid", "$180"}]
      }>
        <:cell>{id}</:cell>
        <:cell>{status}</:cell>
        <:cell numeric>{total}</:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  example :numbers,
          "Numbers",
          "Numeric lines them up on the right, so people can compare them.",
          ~S"""
          <.table>
            <.table_head>
              <:col>Plan</:col>
              <:col numeric>Seats</:col>
              <:col numeric>Per month</:col>
            </.table_head>
            <.table_body>
              <.table_row :for={
                {plan, seats, price} <- [
                  {"Free", 3, "$0"},
                  {"Team", 20, "$240"},
                  {"Business", 150, "$2,100"}
                ]
              }>
                <:cell>{plan}</:cell>
                <:cell numeric label="Seats">{seats}</:cell>
                <:cell numeric label="Per month">{price}</:cell>
              </.table_row>
            </.table_body>
          </.table>
          """

  example :groups,
          "Groups, and what is under a row",
          "Each body has a title. What opens under a row belongs to it.",
          ~S"""
          <.table>
            <.table_head><:col>Project</:col><:col>Uses</:col><:col></:col></.table_head>
            <.table_body title="Delete these first">
              <.table_row>
                <:cell>Website</:cell>
                <:cell>2 databases</:cell>
                <:cell actions>
                  <.button size="sm" phx-click="under" aria-expanded={to_string(@under?)}>Why</.button>
                </:cell>
                <:detail :if={@under?}>Two databases still take copies from it every night.</:detail>
              </.table_row>
            </.table_body>
            <.table_body title="Goes with it">
              <.table_row><:cell>Images</:cell><:cell>1.2 GB</:cell><:cell></:cell></.table_row>
            </.table_body>
          </.table>
          """

  example :placeholder,
          "Add a row",
          "The last row is a button that adds one, or a link to the page that does.",
          ~S"""
          <.table>
            <.table_head>
              <:col>Guest</:col>
              <:col>Table</:col>
            </.table_head>
            <.table_body>
              <.table_row :for={{guest, i} <- Enum.with_index(@guests, 1)}>
                <:cell>{guest}</:cell>
                <:cell>{i}</:cell>
              </.table_row>
              <.table_placeholder_row colspan={2} label="Add guest" phx-click="add-guest" />
            </.table_body>
          </.table>
          """

  example :wide,
          "Many columns",
          "With narrow=\"scroll\" the columns stay on a phone too. The table scrolls in its own box, and the edge that hides columns fades out. As a region with a tab stop, the arrow keys scroll it.",
          ~S"""
          <.table narrow="scroll" tabindex="0" role="region" aria-label="Temperatures">
            <.table_head>
              <:col :for={day <- ~w(City Mon Tue Wed Thu Fri Sat Sun Average)} numeric={day != "City"}>
                {day}
              </:col>
            </.table_head>
            <.table_body>
              <.table_row :for={
                {city, first} <- [{"San Francisco", 14}, {"Copenhagen", 3}, {"Buenos Aires", 27}]
              }>
                <:cell>{city}</:cell>
                <:cell :for={day <- 0..7} numeric>{first + rem(day * 5, 7)}°</:cell>
              </.table_row>
            </.table_body>
          </.table>
          """

  example :phone,
          "On a phone",
          "A row becomes a short block: numbers say what they are, buttons stay beside the first line, and what can wait is left out.",
          ~S"""
          <div style="max-width: 24rem">
            <.table>
              <.table_head>
                <:col>Invoice</:col>
                <:col>Status</:col>
                <:col numeric>Amount</:col>
                <:col hide_below="sm">Sent to</:col>
                <:col><span class="lui-sr-only">Action</span></:col>
              </.table_head>
              <.table_body>
                <.table_row :for={
                  {number, status, color, amount, to} <- [
                    {"INV-1042", "Paid", "success", "$1,250", "billing@example.com"},
                    {"INV-1043", "Open", "warning", "$380", "office@example.com"}
                  ]
                }>
                  <:cell>{number}</:cell>
                  <:cell><.badge color={color}>{status}</.badge></:cell>
                  <:cell numeric label="Amount">{amount}</:cell>
                  <:cell hide_below="sm">{to}</:cell>
                  <:cell actions><.button size="xs" phx-click="saved">Send again</.button></:cell>
                </.table_row>
              </.table_body>
            </.table>
          </div>
          """

  example :sort,
          "Sort by a column",
          "The title is a link, so the order is in the address. The whole row is a link too.",
          ~S"""
          <.table>
            <.table_head sort={@sort} patch_fn={&"/components/table?sort=#{&1}"}>
              <:col sort="name">City</:col>
              <:col>Note</:col>
              <:col sort="guests" sort_first="desc" numeric>Guests</:col>
            </.table_head>
            <.table_body>
              <.table_row :for={city <- @cities} navigate="/components/data-table">
                <:cell>{city.name}</:cell>
                <:cell truncate>{city.note}</:cell>
                <:cell numeric>{city.guests}</:cell>
              </.table_row>
            </.table_body>
          </.table>
          """

  example :empty, "No rows", "One line that can hold a link.", ~S"""
  <.table>
    <.table_head><:col>City</:col><:col numeric>Guests</:col></.table_head>
    <.table_body>
      <:empty>No city matches. <.button variant="link" size="sm">Clear the filter</.button></:empty>
    </.table_body>
  </.table>
  """

  example :press,
          "Choose a cell",
          "A column title and a cell can be the thing to press. Depth puts a row below another one, and colspan lets one cell speak for several columns.",
          ~S"""
          <.table>
            <.table_head>
              <:col>Room</:col>
              <:col
                :for={slot <- ~w(Morning Afternoon Evening)}
                selected={@column == slot}
                on_click={JS.push("column", value: %{name: slot})}
              >
                {slot}
              </:col>
            </.table_head>
            <.table_body>
              <.table_row
                :for={{room, depth, slots} <- @rooms}
                depth={depth}
                selected={@cell && elem(@cell, 0) == room}
              >
                <:cell>{room}</:cell>
                <:cell
                  :for={{slot, state} <- slots}
                  selected={@cell == {room, slot}}
                  on_click={JS.push("cell", value: %{room: room, slot: slot})}
                >
                  <.status_dot color={if state == "Free", do: "success", else: "neutral"} /> {state}
                </:cell>
                <:cell :if={slots == []} colspan={3}>Closed this week</:cell>
              </.table_row>
            </.table_body>
          </.table>
          """

  example :sticky,
          "Rows and columns that stay",
          "For data you know only when it arrives. The first column stays, and the header too once the frame has a height.",
          ~S"""
          <.table sticky tabindex="0" role="region" aria-label="Readings" style="max-height: 15rem">
            <.table_head>
              <:col>Station</:col>
              <:col :for={n <- 1..9} numeric>Hour {n}</:col>
              <:col>Note</:col>
            </.table_head>
            <.table_body>
              <.table_row :for={n <- 1..14}>
                <:cell>Station {n}</:cell>
                <:cell :for={hour <- 1..9} numeric>{rem(n * hour * 7, 31)}°</:cell>
                <:cell truncate>
                  Sensor checked by hand, cleaned and put back at the north side of the hut
                </:cell>
              </.table_row>
            </.table_body>
          </.table>
          """

  @accessibility [
    "It is a real table with column headers, so a screen reader says the column with each cell.",
    "Give a column without a title hidden text, as in “Marked row”.",
    "Color alone does not mark a row for everyone. Say it in a cell too."
  ]

  @cities [
    %{
      name: "Oslo",
      guests: 120,
      note: "The boat leaves at nine, and the harbor is a short walk from the station"
    },
    %{name: "Turin", guests: 340, note: "Two rooms"},
    %{name: "Lyon", guests: 95, note: "Ask for the garden door"}
  ]

  def params(params, socket) do
    sort = params["sort"] || "name"
    field = if String.ends_with?(sort, "guests"), do: :guests, else: :name
    order = if String.starts_with?(sort, "-"), do: :desc, else: :asc
    assign(socket, sort: sort, cities: Enum.sort_by(@cities, &Map.get(&1, field), order))
  end

  def init(socket) do
    assign(socket,
      region: "Paris",
      column: nil,
      cell: {"Oak", "Morning"},
      rooms: [
        {"First floor", 0, []},
        {"Oak", 1, [{"Morning", "Free"}, {"Afternoon", "Taken"}, {"Evening", "Free"}]},
        {"Birch", 1, [{"Morning", "Taken"}, {"Afternoon", "Free"}, {"Evening", "Free"}]},
        {"Garden", 0, [{"Morning", "Free"}, {"Afternoon", "Free"}, {"Evening", "Taken"}]}
      ],
      guests: ["Aiko Mori", "Dan Weiss"],
      under?: false,
      services: [
        {"web", "4f1c2ab", "info", "Deploying"},
        {"api", "9be0d13", "success", "Live"},
        {"worker", "77aa410", "danger", "Failed"}
      ]
    )
  end

  def handle_event("region", %{"name" => name}, socket),
    do: {:noreply, assign(socket, region: name)}

  def handle_event("column", %{"name" => name}, socket),
    do: {:noreply, assign(socket, column: if(socket.assigns.column != name, do: name))}

  def handle_event("cell", %{"room" => room, "slot" => slot}, socket),
    do: {:noreply, assign(socket, cell: {room, slot})}

  def handle_event("under", _params, socket), do: {:noreply, update(socket, :under?, &(!&1))}

  def handle_event("add-guest", _params, socket),
    do: {:noreply, update(socket, :guests, &(&1 ++ ["Guest #{length(&1) + 1}"]))}
end
