defmodule LanternDemoWeb.Site.Readme do
  @moduledoc """
  The install steps in the README of the library, which are those of the site too.

  While `mix.exs` pins a commit of the library, the site shows a version that is not on Hex: the
  steps then name that commit, and `next_version/1` says so. With a release there, both go away.
  """
  use Phoenix.Component
  import LanternDemoWeb.Site.Code

  @path Path.join(Mix.Project.deps_paths().lantern_ui, "README.md")
  @external_resource @path
  @readme File.read!(@path)

  @released "0.10.0"
  @library "https://github.com/go9/lantern-ui"
  @ref Enum.find_value(Mix.Project.config()[:deps], fn dep ->
         elem(dep, 0) == :lantern_ui and is_list(elem(dep, 1)) and elem(dep, 1)[:ref]
       end)

  @on_hex hd(Regex.run(~r/{:lantern_ui, "[^"]+"}/, @readme))
  @requirement if(@ref,
                 do: ~s({:lantern_ui, github: "go9/lantern-ui", ref: "#{@ref}"}),
                 else: @on_hex
               )

  [_, install] = Regex.run(~r/^(## Install\n.*?)^## More$/ms, @readme)

  # The parts between the fences are Markdown, those inside are code.
  @parts Regex.split(~r/^```(\w+)\n(.*?)^```\n/ms, install, include_captures: true)
         |> Enum.map(fn part ->
           part =
             String.replace(part, "https://hexdocs.pm/lantern_ui/LanternUI.Agent.html", "/agent")

           case Regex.run(~r/\A```(\w+)\n(.*)^```\n\z/ms, part) do
             [_, language, code] -> {language, String.replace(code, @on_hex, @requirement)}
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

  slot :inner_block

  @doc "Says that this site is ahead of Hex, while it is."
  def next_version(assigns) do
    assigns = assign(assigns, released: @released, next?: @ref != nil)

    ~H"""
    <p :if={@next?} class="next-version">
      This site shows the next version. On Hex is {@released}, with <.link href={"https://hexdocs.pm/lantern_ui/#{@released}"}>its own docs</.link>. {render_slot(@inner_block)}
    </p>
    """
  end

  def install(assigns) do
    assigns = assign(assigns, parts: @parts, released: @released, next?: @ref != nil)

    ~H"""
    <section :if={@next?}>
      <h2>Which version</h2>
      <p>
        This site shows the next version of Lantern, which is not on Hex yet. The steps below install
        it from GitHub, at the commit this site runs on. Hex has {@released}: many names there are
        different, so use <.link href={"https://hexdocs.pm/lantern_ui/#{@released}"}>its docs</.link> with it.
        Coming from {@released}? See <.link href={source_url("docs/UPGRADING.md")}>what changed</.link>.
      </p>
    </section>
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
