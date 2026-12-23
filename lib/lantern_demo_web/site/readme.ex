defmodule LanternDemoWeb.Site.Readme do
  @moduledoc "The install steps in the README of the library, which are those of the site too."
  use Phoenix.Component
  import LanternDemoWeb.Site.Code

  @path Path.join(Mix.Project.deps_paths().lantern_ui, "README.md")
  @external_resource @path
  @readme File.read!(@path)

  [_, install] = Regex.run(~r/^(## Install\n.*?)^## More$/ms, @readme)

  # The parts between the fences are Markdown, those inside are code.
  @parts Regex.split(~r/^```(\w+)\n(.*?)^```\n/ms, install, include_captures: true)
         |> Enum.map(fn part ->
           case Regex.run(~r/\A```(\w+)\n(.*)^```\n\z/ms, part) do
             [_, language, code] -> {language, code}
             nil -> MDEx.to_html!(part)
           end
         end)
         |> Enum.with_index()

  @requirement hd(Regex.run(~r/{:lantern_ui, "[^"]+"}/, @readme))
  @kilobytes hd(Regex.run(~r/\d+ KB(?= \(compressed\))/, @readme))

  @doc "The line for `mix.exs`."
  def requirement, do: @requirement

  @doc "What Lantern adds to the first page of a new app, as CI measures it."
  def kilobytes, do: @kilobytes

  def install(assigns) do
    assigns = assign(assigns, parts: @parts)

    ~H"""
    <section>
      <%= for {part, i} <- @parts do %>
        <%= case part do %>
          <% {language, code} -> %>
            <div class="example">
              <.code id={"install-#{i}"} source={code} language={if language == "elixir", do: "elixir", else: "heex"} />
            </div>
          <% html -> %>
            {Phoenix.HTML.raw(html)}
        <% end %>
      <% end %>
    </section>
    """
  end
end
