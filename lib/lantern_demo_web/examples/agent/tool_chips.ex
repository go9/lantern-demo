defmodule LanternDemoWeb.Examples.Agent.ToolChips do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  @tools [
    %{label: "Write 204 lines", icon: "pencil-square", target: "ChurnSchedule.tsx"},
    %{label: "Rebuild and verify", icon: "command-line", target: "npm run freeze"}
  ]
  @outputs [
    "+ const windows = slots.filter((s) => s.temp <= -12)\n+ return schedule(windows, { hero: \"pistachio\" })",
    "✓ built in 1.2s\n✓ 34 checks passed"
  ]
  @files [
    %{
      name: "flavors.css",
      added: 13,
      removed: 0,
      diff: " .scoop-card {\n-  gap: 14px;\n+  gap: 12px;\n+  container-type: inline-size;\n }"
    },
    %{
      name: "ChurnSchedule.tsx",
      added: 74,
      removed: 41,
      diff:
        " const slots = coldSlots(week);\n-const windows = slots;\n+const windows = slots.filter(\n+  (s) => s.temp <= -12,\n+);"
    },
    %{
      name: "menu.ts",
      added: 8,
      removed: 2,
      diff: "-export const hero = \"mint-chip\";\n+export const hero = \"pistachio\";"
    }
  ]

  example :run,
          "A run",
          "Open a row to see what came of it. Point at a file to see its diff.",
          ~S"""
          <.tool_chips
            id="run"
            label="4 tool calls, 2 messages"
            open
            more={if @run.files != [], do: 2}
            on_more="show all files"
          >
            <:tool
              :if={@run.tools > 0}
              label="Thinking"
              icon="sparkles"
              note="Planning the churn schedule…"
            >
              Weekend demand carries pistachio, so it churns first. Batch capacity leaves two evening
              freezer windows.
            </:tool>
            <:tool
              :for={tool <- Enum.take(@tools, max(@run.tools - 1, 0))}
              label={tool.label}
              icon={tool.icon}
              target={tool.target}
              output={tool.output}
            />
            <:tool :if={@run.tools > 3} label="Read image" icon="document" target="flavor-chart.png">
              1280 × 720, line chart, three summers. Mint chip trends up 12% through July.
            </:tool>
            <:file
              :for={file <- @run.files}
              name={file.name}
              added={file.added}
              removed={file.removed}
              diff={file.diff}
            />
          </.tool_chips>
          """

  script(:run, [
    {0, tools: 0, files: []},
    {700, tools: 1},
    {700, tools: 2},
    {700, tools: 3},
    {700, tools: 4},
    {700, files: @files}
  ])

  example :clock, "With a clock", "When the run is finished it folds up to one line.", ~S"""
  <.tool_chips
    id="clock"
    label={@clock.label}
    started_at={@clock.started_at}
    finished_at={@clock.finished_at}
  >
    <:tool :for={tool <- @clock.tools} label={tool.label} icon={tool.icon} target={tool.target} />
  </.tool_chips>
  """

  script(:clock, [
    {0,
     label: "Working",
     started_at: DateTime.utc_now(),
     finished_at: nil,
     tools: Enum.take(@tools, 1)},
    {1500, tools: @tools},
    {2500, label: "2 tool calls", finished_at: DateTime.add(DateTime.utc_now(), 4)}
  ])

  example :files,
          "Only files",
          "What a change touched. Without a diff a file is only text.",
          ~S"""
          <.tool_chips id="files" label="Edited 2 files" more={3}>
            <:file name="prices.ex" added={6} removed={1} diff={"-  round(price)\n+  Decimal.round(price, 2)"} />
            <:file name="README.md" added={2} />
          </.tool_chips>
          """

  @keyboard [
    {["Enter"], "Opens or closes the list, or the focused tool."},
    {["Tab"], "Shows the diff of the focused file."},
    {["Escape"], "Closes the diff."}
  ]
  @accessibility [
    "Screen readers hear the label when it changes, and not every tool.",
    "Added and removed lines keep their + and −."
  ]

  def init(socket) do
    tools = for {tool, output} <- Enum.zip(@tools, @outputs), do: Map.put(tool, :output, output)
    assign(socket, tools: tools)
  end
end
