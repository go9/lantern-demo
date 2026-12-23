defmodule LanternDemoWeb.Site.Catalog do
  @moduledoc """
  Every Lantern component once: its name, what it is for, and the everyday words people
  search with. Functions, attributes and slots come from the library itself.
  """
  alias LanternDemoWeb.Docs.Nav
  alias LanternUI.Components, as: C

  @entries [
    {"Actions",
     [
       {C.Button, "Button", "Runs an action or follows a link.",
        "submit action link click cta icon"},
       {C.Dropdown, "Dropdown", "A button that opens a list of actions.",
        "menu actions more kebab"},
       {C.Menu, "Menu", "A menu button or a full menu bar.", "context actions menubar options"},
       {C.Kbd, "Kbd", "A key or shortcut, drawn as keys.", "keyboard shortcut hotkey key"},
       {C.ActionBar, "Action bar", "Page actions that fold into a menu when space runs out.",
        "toolbar buttons overflow"}
     ]},
    {"Forms",
     [
       {C.Form, "Input", "A labelled field with help text and errors.",
        "text field textbox form email number password"},
       {C.Textarea, "Textarea", "Text over several lines.", "multiline comment notes long text"},
       {C.Select, "Select", "Choose one or more options from a list.",
        "dropdown picker options multiselect"},
       {C.Autocomplete, "Autocomplete",
        "Type to find one option, from memory or from the server.",
        "combobox typeahead lookup search select suggestions"},
       {C.Checkbox, "Checkbox", "Turn one option on, or several in a list.",
        "tick check multiple boolean"},
       {C.Radio, "Radio", "Choose exactly one option.", "option group single choice cards"},
       {C.Switch, "Switch", "Turn a setting on or off.", "toggle on off boolean"},
       {C.ColorInput, "Color input", "Pick a color and see its hex value.",
        "colour picker swatch hex"},
       {C.Slider, "Slider", "Set a number by dragging.", "range volume drag number"}
     ]},
    {"Dates",
     [
       {C.Calendar, "Calendar", "One month of days to pick from.", "month date day grid"},
       {C.DatePicker, "Date picker", "Type or pick a date, a time or both.",
        "calendar day time datetime date range"},
       {C.DateRangePopover, "Date range popover", "Pick a period, with presets and a comparison.",
        "date range period from to last 30 days compare"},
       {C.DatetimeField, "Datetime field", "Edit a date or time one part at a time.",
        "date time segmented input"}
     ]},
    {"Lists and records",
     [
       {C.DataTable, "Data table", "Rows you can sort, filter, select and page through.",
        "grid sort filter pagination bulk admin list spreadsheet"},
       {C.Table, "Table", "Rows and columns, without the machinery.", "grid rows columns"},
       {C.Sortable, "Sortable", "Drag items to reorder or move them between lists.",
        "drag drop reorder kanban board"},
       {C.ListRow, "List row", "One dense, clickable line in a list.", "item inbox issue row"},
       {C.ResourceList, "Resource list", "A plain index of projects, files or servers.",
        "index items cards list"},
       {C.DescriptionList, "Description list", "Labels and values for one record.",
        "details properties key value show page"},
       {C.Inspector, "Inspector", "A side column with one record's properties.",
        "properties details sidebar rail"},
       {C.PriceGrid, "Price grid", "Pick one priced option from a matrix.",
        "matrix variants options cells"},
       {C.Pagination, "Pagination", "Move through pages of results.", "pager next previous page"}
     ]},
    {"Charts and activity",
     [
       {LanternUI.Charts, "Charts", "Line, area, bar and sparkline charts drawn on the server.",
        "graph plot line bar area sparkline time series"},
       {C.Stat, "Stat", "One number with its label and trend.", "metric kpi number tile"},
       {C.Timeline, "Timeline", "Events in the order they happened.",
        "history activity feed log steps"},
       {C.Waterfall, "Waterfall", "Steps drawn as bars on one time axis.",
        "trace gantt spans timing"},
       {C.LogView, "Log view", "Timestamped log lines with a severity.",
        "logs console terminal output"},
       {C.Meter, "Meter", "A value inside a known range.", "gauge usage quota level capacity"},
       {C.Progress, "Progress", "How much of a task is done, as a bar or ring.",
        "bar ring percent loading completion"}
     ]},
    {"Status and feedback",
     [
       {C.Alert, "Alert", "A message that stays on the page until it is resolved.",
        "banner callout notice warning error"},
       {C.Toast, "Toast", "A short message that goes away by itself.",
        "notification snackbar flash message"},
       {C.Badge, "Badge", "A short status or count.", "tag chip pill label status"},
       {C.StateGlyph, "State glyph", "Small marks for status, priority and runs.",
        "status icon priority dot indicator"},
       {C.EmptyState, "Empty state", "What to show when there is nothing yet.",
        "blank zero no results placeholder"},
       {C.Skeleton, "Skeleton", "Grey shapes while content loads.",
        "placeholder shimmer loading"},
       {C.Loading, "Loading", "A spinner for short waits.", "spinner busy progress wait"},
       {C.Icon, "Icon", "The built-in line icons.", "svg symbol heroicons glyph"}
     ]},
    {"Overlays",
     [
       {C.Modal, "Modal", "A window over the page that holds focus.",
        "dialog popup overlay lightbox window"},
       {C.AlertDialog, "Alert dialog", "Ask before something that cannot be undone.",
        "confirm confirmation delete are you sure"},
       {C.Sheet, "Sheet", "A panel that slides in from an edge.",
        "drawer slideover side panel offcanvas"},
       {C.Command, "Command", "Search and run anything from the keyboard.",
        "palette spotlight cmdk quick search shortcut"},
       {C.Popover, "Popover", "Content that floats next to its button.",
        "popup bubble floating panel"},
       {C.Tooltip, "Tooltip", "A hint for the control under the pointer.",
        "hint help hover title"}
     ]},
    {"Navigation and layout",
     [
       {C.Layout, "App shell", "Top bar, sidebar and page header around an app.",
        "layout sidebar navigation header page stack"},
       {C.SidePanel, "Side panel", "A right-hand panel people can close.",
        "drawer sidebar collapsible"},
       {C.Tabs, "Tabs", "Switch between views of the same thing.",
        "segmented control pills views"},
       {C.Breadcrumb, "Breadcrumb", "The path from the top of the app to this page.",
        "path trail location"},
       {C.Accordion, "Accordion", "Sections that open and close in place.",
        "collapse expand faq disclosure"},
       {C.Navlist, "Navlist", "A vertical list of links.", "sidebar navigation menu links"},
       {C.Card, "Card", "A titled surface for related content.", "panel box container tile"},
       {C.ScrollArea, "Scroll area", "A region that scrolls on its own.", "overflow scrollbar"},
       {C.Separator, "Separator", "A line between two groups.", "divider rule hr line"}
     ]},
    {"Chat, media and theme",
     [
       {C.Message, "Message", "One chat message with its sender and time.",
        "chat bubble conversation"},
       {C.MessageScroller, "Message scroller", "A transcript that follows new messages.",
        "chat conversation stream transcript"},
       {C.Avatar, "Avatar", "Initials or a picture for a person.", "user profile photo initials"},
       {C.MediaTile, "Media tile", "An image tile for grids and galleries.",
        "image gallery photo card grid thumbnail"},
       {C.Thumbnail, "Thumbnail", "A small image that enlarges on hover.", "image preview photo"},
       {C.Theme, "Theme", "Change tokens while the app runs.",
        "dark mode light colors tokens branding"}
     ]}
  ]

  # Old docs pages that are named differently from their component.
  @old_names %{
    "charts" => "area-chart",
    "avatar" => "chat-kit",
    "message" => "chat-kit",
    "message-scroller" => "chat-kit",
    "meter" => "progress-meter",
    "progress" => "progress-meter"
  }

  # A component with its own examples module has moved to the new page.
  @examples %{"button" => LanternDemoWeb.Examples.Button}

  @doc "All components, by name."
  def all, do: Enum.sort_by(entries(), & &1.name)

  @doc "All components as `{purpose, components}`, in the order the index shows them."
  def purposes, do: entries() |> Enum.chunk_by(& &1.purpose) |> Enum.map(&{hd(&1).purpose, &1})

  defp entries do
    for {purpose, entries} <- @entries, {module, name, summary, words} <- entries do
      slug = slug(name)

      %{
        slug: slug,
        name: name,
        summary: summary,
        words: words,
        purpose: purpose,
        module: module,
        examples: @examples[slug],
        path: old_path(slug) || "/components/#{slug}"
      }
    end
  end

  def get(slug), do: Enum.find(all(), &(&1.slug == slug))

  @doc "Guides, blocks and tools, which still live on their old pages."
  def pages do
    for {id, group} <- [
          {"getting-started", "Guides"},
          {"foundations", "Guides"},
          {"blocks", "Blocks"},
          {"tools", "Tools"}
        ],
        section = Nav.section(id),
        page <- section.pages,
        page.kind != :members do
      %{
        name: page.title,
        summary: page.desc,
        words: "",
        group: group,
        path: Nav.path(page, section)
      }
    end
  end

  @doc "The same pages as `{group, pages}`."
  def groups, do: pages() |> Enum.chunk_by(& &1.group) |> Enum.map(&{hd(&1).group, &1})

  @doc "Public functions of a component with their attributes and slots, as the library declares them."
  def functions(%{module: module}) do
    for {name, %{kind: :def} = spec} <- Enum.sort(module.__components__()), do: {name, spec}
  end

  @doc "Components and pages that match every word, best first."
  def search(query) do
    terms = query |> String.downcase() |> String.split()

    (all() ++ pages())
    |> Enum.map(&{score(&1, terms), &1})
    |> Enum.filter(fn {score, _} -> score > 0 end)
    |> Enum.sort_by(fn {score, entry} -> {-score, entry.name} end)
    |> Enum.map(&elem(&1, 1))
  end

  defp score(entry, terms) do
    name = String.downcase(entry.name)
    words = String.split(entry.words)
    scores = Enum.map(terms, &term_score(&1, name, words, entry))
    if 0 in scores, do: 0, else: Enum.sum(scores)
  end

  defp term_score(term, name, words, entry) do
    cond do
      name == term -> 100
      String.starts_with?(name, term) -> 80
      String.contains?(name, term) -> 60
      term in words -> 50 - Enum.find_index(words, &(&1 == term))
      Enum.any?(words, &String.starts_with?(&1, term)) -> 20
      entry[:module] && term in api_words(entry) -> 10
      true -> 0
    end
  end

  defp api_words(entry) do
    for {name, spec} <- functions(entry),
        word <- [name | Enum.map(spec.attrs ++ spec.slots, & &1.name)],
        do: to_string(word)
  end

  defp old_path(slug) do
    if !@examples[slug], do: Nav.legacy_path(@old_names[slug] || slug)
  end

  defp slug(name), do: name |> String.downcase() |> String.replace(" ", "-")
end
