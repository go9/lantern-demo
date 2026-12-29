defmodule LanternDemoWeb.Site.Catalog do
  @moduledoc """
  Every Lantern component that stays: its name, what it is for, and the everyday words people
  search with. Functions, attributes and slots come from the library itself, and the examples
  from the module in `LanternDemoWeb.Examples` with the same name. An entry without an examples
  module is still to be built: the sidebar has it, and nothing else.
  """
  alias LanternUI.Agent, as: A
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
       {C.SecretDialog, "Secret dialog", "Shows a new secret one time.",
        "api key token recovery codes copy once password"},
       {C.ActionBar, "Action bar", "The buttons of a page, and a menu for the rest.",
        "toolbar actions overflow more menu buttons notice"},
       {C.BrowserStorage, "Browser storage", "Keeps a small value of a page in the browser.",
        "local storage remember dismiss persist"},
       {C.Shortcut, "Shortcut", "One key that does something from anywhere on the page.",
        "keyboard hotkey keybinding keys list navigation j k"},
       {C.Menu, "Menubar", "A row of menus for a screen with many commands.",
        "menu bar file edit view editor commands desktop"},
       {C.Kbd, "Kbd", "A key or shortcut, drawn as keys.", "keyboard shortcut hotkey key"}
     ]},
    {"Forms",
     [
       {C.Form, "Input", "A labelled field with help text and errors.",
        "text field textbox form email number password otp one-time code verification 2fa pin"},
       {C.Textarea, "Textarea", "Text over several lines.", "multiline comment notes long text"},
       {C.Editable, "Editable", "A text that people change where it stands.",
        "inline edit title rename in place"},
       {C.Select, "Select", "Choose one or more options from a list.",
        "dropdown picker options multiselect"},
       {C.Autocomplete, "Autocomplete",
        "Type to find one option, from memory or from the server.",
        "combobox typeahead lookup search select suggestions"},
       {C.TagsInput, "Tags input", "A field for a list of short texts.",
        "chips tokens labels multiple emails list"},
       {C.FieldRows, "Field rows", "A list of fields that people make longer and shorter.",
        "nested form inputs_for add remove repeat dynamic"},
       {C.EnvInput, "Env input", "A field for many NAME=value lines, such as a .env file.",
        "dotenv environment variables secrets paste import key value"},
       {C.FileUpload, "File upload", "A drop area, and a row for each file.",
        "dropzone drag drop attachment upload progress paste"},
       {C.FilePreview, "File preview", "What is in a file, on the page of that file.",
        "viewer picture image pdf csv markdown text document attachment"},
       {C.Checkbox, "Checkbox", "Turn one option on, or several in a list.",
        "tick check multiple boolean"},
       {C.ToggleGroup, "Toggle group", "Buttons to turn on and off, as many as you like.",
        "segmented multiple choice buttons days checkbox group"},
       {C.Radio, "Radio", "Choose exactly one option.", "option group single choice cards"},
       {C.Switch, "Switch", "Turn a setting on or off.", "toggle on off boolean"},
       {C.ColorInput, "Color input", "Pick a color and see its hex value.",
        "colour picker swatch hex"},
       {C.Slider, "Slider", "Set a number by dragging.", "range volume drag number"},
       {C.PriceCell, "Price cell", "Pick one of several options that each have a price.",
        "product variant condition size option choice shop card"}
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
       {C.FilterBar, "Filter bar", "A chip for each filter, and a button that adds more.",
        "chips filters facets query search conditions"},
       {C.Table, "Table", "Rows and columns, without the machinery.", "grid rows columns"},
       {C.SelectionBar, "Selection bar", "What people can do with the things they picked.",
        "bulk actions multi select checkbox toolbar"},
       {C.Board, "Board", "Columns of cards that people move from one to the next.",
        "kanban drag drop columns cards status pipeline"},
       {C.Sortable, "Sortable", "Drag items to reorder or move them between lists.",
        "drag drop reorder kanban board"},
       {C.ListRow, "List row", "One dense, clickable line in a list.", "item inbox issue row"},
       {C.DescriptionList, "Description list", "Labels and values for one record.",
        "details properties key value show page"},
       {C.MediaTile, "Media tile", "A picture with its caption, alone or in a grid.",
        "gallery image photo grid catalog product card"},
       {C.Carousel, "Carousel", "A few cards in one row that people scroll sideways.",
        "slider slideshow swipe scroll row related featured"},
       {C.Gallery, "Gallery", "Screenshots or photos one at a time, and each one large.",
        "lightbox zoom screenshots slider coverflow pictures viewer"},
       {C.PictureWall, "Picture wall", "Rows of pictures that drift past, to open a page.",
        "marquee background hero animated moving showcase"},
       {C.Cover, "Cover", "The wide strip at the top of a profile or a project.",
        "banner header hero gradient background profile"},
       {C.Tilt, "Tilt", "A card that leans toward the pointer and catches light.",
        "3d hover glow spotlight parallax animated card"},
       {C.Rise, "Rise", "Content that comes in when people scroll to it.",
        "animate entrance fade scroll appear motion"},
       {C.Thumbnail, "Thumbnail", "A small picture in a row, larger on hover.",
        "image photo preview zoom table cell"},
       {C.Tree, "Tree", "Items inside items, such as files in folders.",
        "folders files nested hierarchy navigation outline"},
       {C.Pagination, "Pagination", "Move through pages of results.", "pager next previous page"}
     ]},
    {"Charts and activity",
     [
       {LanternUI.Charts, "Charts", "Line, area, bar and sparkline charts drawn on the server.",
        "graph plot line bar area sparkline time series"},
       {C.Stat, "Stat", "One number with its label and trend.", "metric kpi number tile"},
       {C.Gantt, "Gantt", "What ran when, on a time axis that people zoom and move.",
        "timeline schedule time chart zoom pan runs jobs bars"},
       {C.ActivityFeed, "Activity feed", "What goes on, line by line, with the newest in view.",
        "live events stream log follow agent history"},
       {C.Steps, "Steps", "Named steps in a line, and which one it is at.",
        "stepper progress stages wizard phases"},
       {C.Timeline, "Timeline", "Events in the order they happened.",
        "history activity feed log steps"},
       {C.RelativeTime, "Relative time", "How long ago something was, kept right.",
        "ago timeago date timestamp since moment"},
       {C.LogView, "Log view", "Timestamped log lines with a severity.",
        "logs console terminal output"},
       {C.DiffViewer, "Diff viewer", "What changed between two texts.",
        "compare changes code revision version"},
       {C.FlowCanvas, "Flow canvas", "Boxes and lines that people connect by dragging.",
        "graph nodes edges diagram dependency topology network canvas workflow connect"},
       {C.Progress, "Progress", "How much of a task is done, as a bar or ring.",
        "bar ring percent loading completion usage quota"},
       {C.Meter, "Meter", "How much there is of something, and if that is good.",
        "gauge storage battery level capacity score"},
       {C.TimeStrip, "Time strip", "One run in one line, with a part of the time to choose.",
        "timeline scrubber brush range trace run minimap duration"},
       {C.Waterfall, "Waterfall", "How long each step took, on one axis.",
        "gantt trace duration steps build request timing"}
     ]},
    {"Status and feedback",
     [
       {C.Alert, "Alert", "A message that stays on the page until it is resolved.",
        "banner callout notice warning error"},
       {C.Toast, "Toast", "A short message that goes away by itself.",
        "notification snackbar flash message"},
       {C.Badge, "Badge", "A short status or count.", "tag chip pill label status"},
       {C.StatusDot, "Status dot", "A dot with a word: how one thing is now.",
        "live online offline health state indicator"},
       {C.ResultList, "Result list", "What is known about one thing, and what is only said.",
        "checks checklist verified evidence claims review pass fail tests summary"},
       {C.StatusGlyph, "Status glyph", "Small marks for status and priority.",
        "status icon priority dot indicator"},
       {C.HostBadge, "Host badge", "The service that runs an app or a database.",
        "provider cloud platform region deployment"},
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
       {C.InlineForm, "Inline form", "A short form or a question that opens in the page.",
        "confirm type the name delete invite in place edit are you sure small form"},
       {C.AlertDialog, "Alert dialog", "Ask before something that cannot be undone.",
        "confirm confirmation delete are you sure"},
       {C.Sheet, "Sheet", "A panel that slides in from an edge.",
        "drawer slideover offcanvas panel"},
       {C.Command, "Command", "Search and run anything from the keyboard.",
        "palette spotlight cmdk quick search shortcut"},
       {C.Popover, "Popover", "Content that floats next to its button.",
        "popup bubble floating panel"},
       {C.InfoTip, "Info tip", "An \"i\" that opens a short explanation.",
        "help hint information explain toggletip"},
       {C.Tooltip, "Tooltip", "A hint for the control under the pointer.",
        "hint help hover title"}
     ]},
    {"Navigation and layout",
     [
       {C.Layout, "App shell", "Top bar, sidebar and page header around an app.",
        "layout sidebar navigation header page stack"},
       {C.Page, "Page layout", "Width, sections and a side column for the body of a page.",
        "container section toolbar detail aside columns width"},
       {C.TopShell, "Top shell", "A bar with links, search and actions over the page.",
        "header navbar navigation bar topbar layout search trigger"},
       {C.ChatList, "Chat list",
        "The chats of an app beside its menu, with a ring for how far each is.",
        "conversations agents second sidebar two bars rail threads progress ring unread"},
       {C.Navlist, "Navlist", "Links in a column, with groups that open.",
        "sidebar navigation menu links vertical"},
       {C.Toc, "Toc", "The headings of a long page, with a mark where people read.",
        "table of contents on this page outline headings scrollspy docs article"},
       {C.SidePanel, "Side panel", "Properties beside the content.",
        "inspector properties details sidebar aside drawer"},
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
       {C.Prose, "Prose", "The look of running text, such as Markdown.",
        "typography article markdown rich text html"},
       {C.PostCard, "Post card", "One entry in a list of articles, posts or release notes.",
        "blog post article news changelog release notes entry feed"},
       {C.Diagram, "Diagram", "A flow or sequence chart written as text, such as Mermaid.",
        "mermaid flowchart sequence chart graph drawing svg markdown blog"},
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
     ]},
    {"Agent",
     [
       {A.LoadingState, "Loading state", "An agent at work, on what and for how long.",
        "ai spinner busy progress elapsed timer waiting pixel grid"},
       {A.Thinking, "Thinking", "What an agent did to get to its answer, step by step.",
        "ai reasoning steps trace search tools chain of thought"},
       {A.StreamingText, "Streaming text", "An answer that types itself out, with its sources.",
        "ai answer markdown citations follow up"},
       {A.ApprovalCard, "Approval card", "Questions the agent asks before it acts.",
        "ai human in the loop confirm permission question"},
       {A.ApprovalExpired, "Approval expired", "A request nobody answered in time.",
        "ai timeout lapsed countdown retry"},
       {A.AgentAsk, "Agent ask", "One thing the agent needs now. The rest waits behind it.",
        "ai question request queue stack"},
       {A.ToolChips, "Tool chips", "Edits and tool calls as small chips.",
        "ai function call code edit command"},
       {A.TaskRows, "Task rows", "What each agent is doing: running, failed or done.",
        "ai status jobs list capsules"},
       {A.TaskPlan, "Task plan", "Approve a plan, then watch the same card run it.",
        "ai todo steps approve run"},
       {A.Chat, "Chat", "A chat panel with tabs, answers and a composer.",
        "ai conversation assistant messages"},
       {A.PromptBar, "Prompt bar", "Where people write to the agent, with sources and commands.",
        "ai composer input mention slash model picker dictation"},
       {A.RecommendationCard, "Recommendation card",
        "What the agent suggests and how sure it is.", "ai suggestion confidence meter"},
       {A.ContextCards, "Context cards", "The passages an answer is based on.",
        "ai rag retrieval sources knowledge chunks"},
       {A.DiffTable, "Diff table", "Changes the agent proposes in a table.",
        "ai edits review accept reject rows"},
       {A.RecordsTable, "Records table", "Records with tags, sorting and status.",
        "crm grid contacts companies"},
       {A.FilterTable, "Filter table", "Status chips that filter live rows.",
        "chips status filter live"},
       {A.SidebarNav, "Sidebar nav", "Workspaces and chats at the side, open or collapsed.",
        "navigation workspace chats history"},
       {A.Search, "Search", "Find a command or a chat as you type.",
        "command palette filter empty state"},
       {A.Flowchart, "Flowchart", "A trigger, its conditions and what follows.",
        "workflow automation nodes canvas"},
       {A.InsightCards, "Insight cards", "Findings with live charts, one page at a time.",
        "ai analytics chart carousel"},
       {A.CodeBlock, "Code block", "Code with line numbers, or what changed in it.",
        "ai source listing diff copy"},
       {A.FineTuneCard, "Fine-tune card", "Properties the agent adjusts, open to correction.",
        "ai inspector design properties"},
       {A.SelectionActions, "Selection actions", "Hand a marked passage to the agent.",
        "ai highlight rewrite toolbar"},
       {A.AgentScreen, "Agent screen", "Watch the screen an agent works on.",
        "ai computer use browser remote record"},
       {A.AgentAvatar, "Agent avatar", "A marble grown from the agent's name.",
        "ai profile picture identity"},
       {A.CredentialSetup, "Credential setup", "Paste the keys in any order, then connect.",
        "api key secret token integration"},
       {A.AutomationSentence, "Automation sentence", "An automation as a sentence to edit.",
        "ai rule trigger schedule tags"},
       {A.Text, "Text", "Shimmering labels, names and values inside a sentence.",
        "shimmer entity chip pill value status inline"}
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
       {"/blocks/editor", "Editor", "A long text with its settings and versions."},
       {"/blocks/requests", "Request log", "A table with the open row beside it."},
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
  @leaving ~w(menu dropdown_custom line_chart area_chart page_header form_actions form_group)a

  @doc "All components with a finished page, by name."
  def all, do: entries() |> Enum.filter(& &1.ready) |> Enum.sort_by(& &1.name)

  @doc "The same as `{purpose, components}`, in the order the index shows them."
  def purposes, do: entries() |> Enum.filter(& &1.ready) |> by_purpose()

  @doc "Everything the sidebar lists, with the components that are still to be built."
  def sidebar do
    for {group, entries} <- by_purpose(entries()) ++ groups(),
        do: {group, if(group == "Agent", do: [agent() | entries], else: entries)}
  end

  @doc "The page that shows the agent components together."
  def agent do
    %{
      name: "Overview",
      summary: "A conversation with an agent that uses them together, with its code.",
      words: "agent ai chat conversation assistant example llm together",
      group: "Agent",
      path: "/agent"
    }
  end

  defp by_purpose(entries),
    do: entries |> Enum.chunk_by(& &1.purpose) |> Enum.map(&{hd(&1).purpose, &1})

  defp entries do
    for {purpose, entries} <- @entries, {module, name, summary, words} <- entries do
      slug = slug(name)
      examples = examples(purpose, slug)

      %{
        slug: slug,
        name: name,
        summary: summary,
        words: words,
        purpose: purpose,
        module: module,
        examples: examples,
        ready: Code.ensure_loaded?(examples),
        path: "/components/#{slug}"
      }
    end
  end

  def get(slug), do: Enum.find(entries(), &(&1.slug == slug))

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

    ([%{agent() | name: "Agent overview"} | all()] ++ pages())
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

  defp examples(purpose, slug) do
    folder =
      if purpose == "Agent", do: LanternDemoWeb.Examples.Agent, else: LanternDemoWeb.Examples

    Module.concat(folder, slug |> String.replace("-", "_") |> Macro.camelize())
  end

  defp slug(name), do: name |> String.downcase() |> String.replace(" ", "-")
end
