defmodule LanternDemoWeb.Site.Readme do
  @moduledoc """
  The install steps in the README of the library, which are those of the site too. They name the
  newest release on Hex, also while `mix.exs` pins a commit.
  """
  use Phoenix.Component
  import LanternDemoWeb.Site.Code

  @path Path.join(Mix.Project.deps_paths().lantern_ui, "README.md")
  @external_resource @path
  @readme File.read!(@path)

  @library "https://github.com/go9/lantern-ui"
  @ref Enum.find_value(Mix.Project.config()[:deps], fn dep ->
         elem(dep, 0) == :lantern_ui and is_list(elem(dep, 1)) and elem(dep, 1)[:ref]
       end)

  @requirement hd(Regex.run(~r/{:lantern_ui, "[^"]+"}/, @readme))

  [_, install] = Regex.run(~r/^(## Install\n.*?)^## More$/ms, @readme)

  # The parts between the fences are Markdown, those inside are code.
  @parts Regex.split(~r/^```(\w+)\n(.*?)^```\n/ms, install, include_captures: true)
         |> Enum.map(fn part ->
           part =
             String.replace(part, "https://hexdocs.pm/lantern_ui/LanternUI.Agent.html", "/agent")

           case Regex.run(~r/\A```(\w+)\n(.*)^```\n\z/ms, part) do
             [_, language, code] -> {language, code}
             nil -> MDEx.to_html!(part)
           end
         end)
         |> Enum.with_index()

  @kilobytes hd(Regex.run(~r/\d+ KB(?= \(compressed\))/, @readme))

  @doc "The line for `mix.exs`."
  def requirement, do: @requirement

  @doc "What Lantern adds to the first page of a new app, as CI measures it."
  def kilobytes, do: @kilobytes

  @doc "A file of the library as this site shows it."
  def source_url(file), do: "#{@library}/blob/#{@ref || "main"}/#{file}"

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
