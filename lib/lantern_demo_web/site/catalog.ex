defmodule LanternDemoWeb.Site.Catalog do
  @moduledoc """
  Every Lantern component that stays: its name, what it is for, and the everyday words people
  search with. Functions, attributes and slots come from the library itself, and the examples
  from the module in `LanternDemoWeb.Examples` with the same name.
  """
  alias LanternUI.Components, as: C

  @entries [
    {"Actions",
     [
       {C.Button, "Button", "Runs an action or follows a link.",
        "submit action link click cta icon"},
       {C.Dropdown, "Dropdown", "A button that opens a list of actions.",
        "menu actions more kebab context options"},
       {C.CopyButton, "Copy button", "Puts a text, a command or a secret on the clipboard.",
        "clipboard copy secret api key token command snippet reveal"},
       {C.Shortcut, "Shortcut", "One key that does something from anywhere on the page.",
        "keyboard hotkey keybinding keys list navigation j k"},
       {C.Menu, "Menubar", "A row of menus for a screen with many commands.",
        "menu bar file edit view editor commands desktop"},
       {C.Kbd, "Kbd", "A key or shortcut, drawn as keys.", "keyboard shortcut hotkey key"}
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
       {C.TagsInput, "Tags input", "A field for a list of short texts.",
        "chips tokens labels multiple emails list"},
       {C.FileUpload, "File upload", "A drop area, and a row for each file.",
        "dropzone drag drop attachment upload progress paste"},
       {C.Checkbox, "Checkbox", "Turn one option on, or several in a list.",
        "tick check multiple boolean"},
       {C.ToggleGroup, "Toggle group", "Buttons to turn on and off, as many as you like.",
        "segmented multiple choice buttons days checkbox group"},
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
        "calendar day time datetime date range period from to"},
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
       {C.DescriptionList, "Description list", "Labels and values for one record.",
        "details properties key value show page"},
       {C.Tree, "Tree", "Items inside items, such as files in folders.",
        "folders files nested hierarchy navigation outline"},
       {C.Pagination, "Pagination", "Move through pages of results.", "pager next previous page"}
     ]},
    {"Charts and activity",
     [
       {LanternUI.Charts, "Charts", "Line, area, bar and sparkline charts drawn on the server.",
        "graph plot line bar area sparkline time series"},
       {C.Stat, "Stat", "One number with its label and trend.", "metric kpi number tile"},
       {C.Timeline, "Timeline", "Events in the order they happened.",
        "history activity feed log steps"},
       {C.RelativeTime, "Relative time", "How long ago something was, kept right.",
        "ago timeago date timestamp since moment"},
       {C.LogView, "Log view", "Timestamped log lines with a severity.",
        "logs console terminal output"},
       {C.DiffViewer, "Diff viewer", "What changed between two texts.",
        "compare changes code revision version"},
       {C.Progress, "Progress", "How much of a task is done, as a bar or ring.",
        "bar ring percent loading completion meter gauge usage quota"}
     ]},
    {"Status and feedback",
     [
       {C.Alert, "Alert", "A message that stays on the page until it is resolved.",
        "banner callout notice warning error"},
       {C.Toast, "Toast", "A short message that goes away by itself.",
        "notification snackbar flash message"},
       {C.Badge, "Badge", "A short status or count.", "tag chip pill label status"},
       {C.StateGlyph, "Status glyph", "Small marks for status and priority.",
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
        "drawer slideover side panel offcanvas inspector"},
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
       {C.Settings, "Settings", "A page of forms that save on their own, and a danger zone.",
        "preferences account options danger zone form page"},
       {C.SplitPane, "Split pane", "Two columns that people can resize.",
        "resizable columns panels master detail divider"},
       {C.Tabs, "Tabs", "Switch between views of the same thing.",
        "segmented control pills views"},
       {C.Breadcrumb, "Breadcrumb", "The path from the top of the app to this page.",
        "path trail location"},
       {C.Accordion, "Accordion", "Sections that open and close in place.",
        "collapse expand faq disclosure"},
       {C.Collapsible, "Collapsible", "One section that opens and closes.",
        "disclosure details expand collapse show hide toggle"},
       {C.Card, "Card", "A titled surface for related content.", "panel box container tile"},
       {C.Separator, "Separator", "A line between two groups.", "divider rule hr line"}
     ]},
    {"Chat and theme",
     [
       {C.Message, "Message", "One chat message with its sender and time.",
        "chat bubble conversation"},
       {C.MessageScroller, "Message scroller", "A transcript that follows new messages.",
        "chat conversation stream transcript"},
       {C.Avatar, "Avatar", "Initials or a picture for a person.", "user profile photo initials"},
       {C.Theme, "Theme", "Change tokens while the app runs.",
        "dark mode light colors tokens branding"}
     ]}
  ]

  @pages [
    {"Guides",
     [
       {"/docs/getting-started/installation", "Installation", "Add Lantern to a Phoenix app."},
       {"/docs/getting-started/ai", "AI legibility", "Help coding agents use Lantern well."},
       {"/docs/foundations/colors", "Colors", "Every color is a token you can set."},
       {"/docs/foundations/typography", "Typography", "Font families and text sizes."},
       {"/docs/foundations/spacing", "Spacing", "Space, corners and density."}
     ]},
    {"Blocks",
     [
       {"/blocks/app-shell", "Shell", "Sidebar, top bar and content."},
       {"/blocks/dashboard", "Dashboard", "Stats, a chart and recent activity."},
       {"/blocks/list", "List", "Filter chips, search and a flat list."},
       {"/blocks/detail", "Detail", "A record with its properties at the side."},
       {"/blocks/settings", "Settings", "Grouped settings forms."},
       {"/blocks/form", "Create form", "A form that checks what people type."},
       {"/blocks/login", "Login", "A sign-in card."},
       {"/blocks/destructive", "Destructive flow", "Confirm before you delete."}
     ]},
    {"Tools",
     [
       {"/db", "DB viewer", "A Postgres table editor."},
       {"/storage", "S3 viewer", "An S3 file manager."},
       {"/livecode", "LiveCode", "A code editor in the browser."}
     ]}
  ]

  # Functions the library will fold into another one or remove. New code should not learn them.
  @leaving ~w(menu dropdown_custom line_chart area_chart page_header
              state_glyph run_glyph sync_glyph source_glyph form_actions form_group)a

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
        examples: examples(name),
        path: "/components/#{slug}"
      }
    end
  end

  def get(slug), do: Enum.find(all(), &(&1.slug == slug))

  @doc "Guides, blocks and tools."
  def pages do
    for {group, pages} <- @pages, {path, name, summary} <- pages do
      %{name: name, summary: summary, words: "", group: group, path: path}
    end
  end

  @doc "The same pages as `{group, pages}`."
  def groups, do: pages() |> Enum.chunk_by(& &1.group) |> Enum.map(&{hd(&1).group, &1})

  @doc "Public functions of a component with their attributes and slots, as the library declares them."
  def functions(%{module: module}) do
    for {name, %{kind: :def} = spec} <- Enum.sort(module.__components__()),
        name not in @leaving,
        do: {name, spec}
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

  defp examples(name) do
    Module.concat(
      LanternDemoWeb.Examples,
      name |> slug() |> String.replace("-", "_") |> Macro.camelize()
    )
  end

  defp slug(name), do: name |> String.downcase() |> String.replace(" ", "-")
end
