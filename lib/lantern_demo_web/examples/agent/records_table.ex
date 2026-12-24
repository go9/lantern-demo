defmodule LanternDemoWeb.Examples.Agent.RecordsTable do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @rows [
    {"aurora", "Aurora Scoops — Reykjavík", ~w(Gelato Seasonal), "9 days ago", :strong,
     "aurora-scoops.example.com"},
    {"kumo", "Kumo Creamery — Tokyo", ~w(B2C Cafe Vegan), "3 weeks ago", :strong,
     "kumo-creamery.example.com"},
    {"sol-nieve", "Sol y Nieve — Buenos Aires", ~w(Gelato Local), "2 months ago", :weak,
     "sol-y-nieve.example.com"},
    {"maple-orbit", "Maple Orbit — Montréal", ~w(B2B Wholesale Seasonal), "15 days ago", :weak,
     "maple-orbit.example.com"},
    {"blue-fig", "Blue Fig Gelato — Florence", ~w(Gelato Cafe), "over 1 year ago", :veryweak,
     "blue-fig.example.com"},
    {"sahara-swirl", "Sahara Swirl — Marrakech", ~w(Sorbet Local), "5 months ago", :veryweak,
     nil},
    {"cloudberry", "Cloudberry Cone — Helsinki", ~w(Dairy-free Seasonal), "No contact", :none,
     "cloudberry-cone.example.com"},
    {"palm-sugar", "Palm Sugar Creamery — Bangkok", ~w(B2C Vegan), "3 months ago", :veryweak,
     "palm-sugar.example.com"},
    {"cape-vanilla", "Cape Vanilla Co. — Cape Town", ~w(Wholesale Imports), "over 1 year ago",
     :veryweak, "cape-vanilla.example.com"},
    {"andes-snow", "Andes Snow Creamery — Quito", ~w(Gelato Catering), "almost 2 years ago",
     :veryweak, nil},
    {"tasman-sea", "Tasman Sea Gelato — Hobart", ~w(Gelato Local), "2 months ago", :weak,
     "tasman-sea.example.com"},
    {"silk-road", "Silk Road Sorbet — Tbilisi", ~w(Sorbet Imports), "about 1 month ago", :weak,
     "silk-road.example.com"}
  ]
  @tags %{
    "Gelato" => 4,
    "Sorbet" => 5,
    "Dairy-free" => 6,
    "Local" => 3,
    "B2C" => "success",
    "Vegan" => "success",
    "B2B" => 2,
    "Wholesale" => 2,
    "Seasonal" => "warning",
    "Imports" => "warning",
    "Cafe" => "danger",
    "Catering" => 1
  }
  @strengths %{
    strong: {"Very strong", "success", 3},
    weak: {"Weak", "warning", 2},
    veryweak: {"Very weak", "danger", 1},
    none: {"No contact yet", "neutral", 0}
  }
  @pool [
    "Frost & Ladle",
    "Polar Pint",
    "Meltwater",
    "Cirrus Scoops",
    "Golden Churn",
    "Velvet Freeze"
  ]
  @kinds [
    {"Text", "bars-3"},
    {"File", "document"},
    {"Collection", "circle-stack"},
    {"Single select", "check-circle"},
    {"Multi select", "check"},
    {"URL", "globe-alt"},
    {"Reference", "bookmark"},
    {"JSON", "window"},
    {"File splitter", "view-columns"}
  ]

  example :records, "Companies", "Add a column behind the plus and let the agent fill it.", ~S"""
  <.records_table
    id="companies"
    label="companies"
    rows={@companies}
    sort_by={@sort_by}
    sort_dir={@sort_dir}
    on_sort="sort"
    selected={@selected}
    on_select="select"
  >
    <:col :let={c} label="Company" key="name" width={270}>
      <.link :if={c.website} href={"https://#{c.website}"} title={c.name}>{c.name}</.link>
      {if !c.website, do: c.name}
    </:col>
    <:col :let={c} label="Categories" key="tags" icon="funnel" width={275} pending={waits(@left, "tags")}>
      <.tags tags={colored(c)} />
    </:col>
    <:col :let={c} label="Last interaction" key="last" icon="calendar" width={190} sortable pending={waits(@left, "last")}>
      {c.last}
    </:col>
    <:col :let={c} label="Connection strength" key="strength" icon="check-circle" width={210} sortable pending={waits(@left, "strength")}>
      <.pill dot color={strength(c, 1)}>{strength(c, 0)}</.pill>
    </:col>
    <:col :let={c} label="Links" key="website" icon="globe-alt" width={175} pending={waits(@left, "website")}>
      <.link :if={c.website} href={"https://#{c.website}"} target="_blank">{c.website}</.link>
      {if !c.website, do: "–"}
    </:col>
    <:col :let={c} :if={@added} label={@added.label} key="rivals" icon={@added.icon} width={240} pending={waits(@left, "rivals")}>
      {c.rivals}
    </:col>

    <:menu :for={key <- ~w(name tags last strength website rivals)} key={key}>
      <.records_setting :for={{name, choices} <- @choices} label={name}>
        <.dropdown id={"#{name}-#{key}"} placement="bottom-end">
          <:toggle>
            <.button size="sm" variant="ghost">
              {@settings[{key, name}] || hd(choices)}<.icon name="chevron-right" />
            </.button>
          </:toggle>
          <.dropdown_button
            :for={choice <- choices}
            phx-click={JS.push("set", value: %{key: key, name: name, to: choice})}
          >
            {choice}
          </.dropdown_button>
        </.dropdown>
      </.records_setting>
      <.records_setting label="Grounding">
        <.tooltip id={"about-#{key}"} value="The model checks each value against your sources.">
          <.button size="icon-xs" variant="ghost" aria-label="About grounding">
            <.icon name="information-circle" />
          </.button>
        </.tooltip>
        <.switch id={"grounding-#{key}"} name="grounding" size="sm" color="accent" aria-label="Grounding" />
      </.records_setting>
      <.textarea
        id={"prompt-#{key}"}
        name="prompt"
        rows={3}
        aria-label="Prompt"
        placeholder="Set a prompt"
        value={@prompts[key]}
      />
      <.button variant="outline" phx-click={close(key) |> JS.push("calculate", value: %{key: key})}>
        <.icon name="arrow-path" />Go calculate
      </.button>
      <hr />
      <.records_action icon="adjustments-horizontal" phx-click={JS.toggle(to: "#more-#{key}")}>
        More settings
      </.records_action>
      <.records_action :if={key == "rivals"} icon="x-mark" phx-click="remove">
        Hide from view
      </.records_action>
      <div id={"more-#{key}"} hidden>
        <.records_setting :for={{name, on} <- @more} label={name}>
          <.switch
            id={"#{name}-#{key}"}
            name={name}
            checked={on}
            size="sm"
            color="accent"
            aria-label={name}
          />
        </.records_setting>
      </div>
    </:menu>
    <:new_col :for={{kind, icon} <- @kinds} icon={icon} on_click={JS.push("add", value: %{kind: kind, icon: icon})}>
      {kind}
    </:new_col>

    <:foot key="name"><b>{length(@companies)}</b> count</:foot>
    <:foot key="tags">
      <.dropdown id="calculation" placement="top-start">
        <:toggle>
          <.button size="sm" variant="ghost"><.icon :if={!@calculation} name="plus" />{@calculation || "Add calculation"}</.button>
        </:toggle>
        <.dropdown_button phx-click="count" phx-value-what="tags">Count tags</.dropdown_button>
        <.dropdown_button phx-click="count" phx-value-what="unique">Count different tags</.dropdown_button>
      </.dropdown>
    </:foot>
    <:foot key="strength"><.pill dot color="warning">{average(@companies)}% average</.pill></:foot>
    <:foot key="website">{Enum.count(@companies, & &1.website)} links</:foot>
    <:foot key="rivals">{Enum.count(@companies, & &1.rivals)} filled</:foot>
  </.records_table>
  """

  example :small, "Only rows", "Without menus a click on a heading sorts by it.", ~S"""
  <.records_table
    id="few"
    label="Suppliers"
    rows={Enum.take(@companies, 4)}
    sort_by={@sort_by}
    sort_dir={@sort_dir}
    on_sort="sort"
  >
    <:col :let={c} label="Supplier" key="name" width={240} sortable>{c.name}</:col>
    <:col :let={c} label="Last interaction" key="last" sortable>{c.last}</:col>
  </.records_table>
  """

  example :fill, "Fill a box", "With fill it is as high as what is around it.", ~S"""
  <div style="height: 260px; border-radius: 12px; overflow: hidden">
    <.records_table id="filled" label="Leads" rows={@companies} fill>
      <:col :let={c} label="Company">{c.name}</:col>
      <:col :let={c} label="Categories" width={160}><.tags tags={colored(c)} /></:col>
    </.records_table>
  </div>
  """

  @keyboard [
    {["Tab"], "Goes through the headings, their arrows and edges, and the checkboxes."},
    {["ArrowLeft", "ArrowRight"], "On the edge of a heading: a narrower or wider column."},
    {["Home", "End"], "As narrow or as wide as it can be."},
    {["Escape"], "Closes a menu."}
  ]
  @accessibility [
    "Screen readers hear which way a column is sorted, and once that a column is calculating.",
    "Tags that do not fit are still read."
  ]

  def init(socket) do
    assign(socket,
      companies: companies(),
      sort_by: "name",
      sort_dir: "asc",
      selected: [],
      added: nil,
      left: %{},
      calculation: nil,
      kinds: @kinds,
      choices: [
        {"Type", Enum.map(@kinds, &elem(&1, 0))},
        {"Tool", ["Sprinkles 5", "Sprinkles Mini", "Web search", "Typed in"]},
        {"Inputs", ["Company", "Categories", "Last interaction", "Links"]}
      ],
      settings: %{
        {"tags", "Type"} => "Multi select",
        {"strength", "Type"} => "Single select",
        {"website", "Type"} => "URL",
        {"website", "Tool"} => "Web search",
        {"rivals", "Tool"} => "Web search"
      },
      more: ["Required value": true, "Allow empty results": false, "Show confidence": true],
      prompts: %{
        "tags" => "Tag each company with its market categories.",
        "strength" => "Score the relationship from the last interaction.",
        "website" => "Find the website of the company.",
        "rivals" => "Find competitors for the company."
      }
    )
  end

  def handle_event("sort", %{"by" => by, "dir" => dir}, socket) do
    value =
      case by do
        "strength" -> &strength(&1, 2)
        key -> &Map.fetch!(&1, String.to_existing_atom(key))
      end

    companies =
      Enum.sort_by(socket.assigns.companies, value, if(dir == "desc", do: :desc, else: :asc))

    {:noreply, assign(socket, companies: companies, sort_by: by, sort_dir: dir)}
  end

  def handle_event("select", %{"all" => all}, socket) do
    ids = if all == "true", do: Enum.map(socket.assigns.companies, & &1.id), else: []
    {:noreply, assign(socket, selected: ids)}
  end

  def handle_event("select", %{"id" => id}, socket) do
    selected = socket.assigns.selected
    selected = if id in selected, do: List.delete(selected, id), else: [id | selected]
    {:noreply, assign(socket, selected: selected)}
  end

  def handle_event("add", %{"icon" => icon}, socket),
    do: {:noreply, assign(socket, added: %{label: "Competitors", icon: icon})}

  def handle_event("remove", _params, socket), do: {:noreply, assign(socket, added: nil)}

  def handle_event("set", %{"key" => key, "name" => name, "to" => to}, socket),
    do: {:noreply, update(socket, :settings, &Map.put(&1, {key, name}, to))}

  def handle_event("count", %{"what" => what}, socket) do
    tags = Enum.flat_map(socket.assigns.companies, & &1.tags)

    text =
      if what == "unique",
        do: "#{tags |> Enum.uniq() |> length()} different",
        else: "#{length(tags)} tags"

    {:noreply, assign(socket, calculation: text)}
  end

  # The agent answers row by row.
  def handle_event("calculate", %{"key" => key}, socket) do
    if socket.assigns.left == %{}, do: send(self(), "calculated")
    ids = Enum.map(socket.assigns.companies, & &1.id)
    {:noreply, update(socket, :left, &Map.put(&1, key, ids))}
  end

  def handle_event("calculated", _params, socket) do
    left = for {key, [_done | [_ | _] = ids]} <- socket.assigns.left, into: %{}, do: {key, ids}
    if left != %{}, do: Process.send_after(self(), "calculated", 110)

    companies =
      with ["" <> id | _] <- socket.assigns.left["rivals"] do
        for {c, i} <- Enum.with_index(socket.assigns.companies),
            do: if(c.id == id, do: %{c | rivals: rivals(i)}, else: c)
      else
        _none -> socket.assigns.companies
      end

    {:noreply, assign(socket, companies: companies, left: left)}
  end

  defp companies do
    for {id, name, tags, last, strength, website} <- @rows do
      %{
        id: id,
        name: name,
        tags: tags,
        last: last,
        strength: strength,
        website: website,
        rivals: nil
      }
    end
  end

  def waits(left, key), do: &(&1.id in Map.get(left, key, []))

  defp rivals(i), do: "#{Enum.at(@pool, rem(i, 6))}, #{Enum.at(@pool, rem(i + 3, 6))}"

  def colored(company), do: for(tag <- company.tags, do: {tag, @tags[tag]})
  def strength(company, part), do: elem(@strengths[company.strength], part)

  def average(companies) do
    round(Enum.sum_by(companies, &strength(&1, 2)) / length(companies) / 3 * 100)
  end

  def close(key),
    do:
      JS.dispatch("lantern:popover:set-open",
        to: "#companies-#{key}-menu",
        detail: %{open: false}
      )
end
