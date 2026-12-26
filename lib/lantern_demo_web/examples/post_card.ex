defmodule LanternDemoWeb.Examples.PostCard do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :blog,
          "A blog",
          "Each entry: a label, the title as the one link, a summary, who and when, tags.",
          ~S"""
          <div>
            <.post_card
              :for={post <- @posts}
              title={post.title}
              patch={"/components/post-card?post=#{post.id}"}
              label={post.team}
              summary={post.summary}
              date={post.date}
              author={post.author}
              tags={post.tags}
            />
          </div>
          <p aria-live="polite">{if @open, do: "Opened: #{@open}", else: "Open one by its title."}</p>
          """

  example :filter,
          "Filtered by a tag",
          "The tag is in the address, so each filter is a link people can share.",
          ~S"""
          <.tabs_list active_tab={@tag} aria-label="Tag">
            <:tab :for={tag <- ~w(all billing search)} name={tag} patch={"/components/post-card?tag=#{tag}"}>
              {String.capitalize(tag)}
            </:tab>
          </.tabs_list>
          <div>
            <.post_card
              :for={post <- @posts}
              :if={@tag == "all" or @tag in post.tags}
              title={post.title}
              href="#"
              summary={post.summary}
              date={post.date}
              tags={post.tags}
            />
          </div>
          """

  example :wide,
          "One row per entry",
          "For a list with the whole page to itself: the day at the left, the label and tags at the right.",
          ~S"""
          <div>
            <.post_card
              :for={post <- @posts}
              wide
              title={post.title}
              href="#"
              label={post.team}
              summary={post.summary}
              date={post.date}
              tags={post.tags}
            />
          </div>
          """

  example :changelog,
          "Release notes under a section",
          "An h3 under the section heading, and only the day.",
          ~S"""
          <h2>Releases</h2>
          <.post_card heading="h3" title="Version 4.2" href="#" date={~D[2026-02-10]} summary="Exports keep their filters." />
          <.post_card heading="h3" title="Version 4.1" href="#" date={~D[2026-01-22]} />
          """

  def init(socket) do
    assign(socket,
      open: nil,
      tag: "all",
      posts: [
        %{
          id: 1,
          team: "Billing",
          title: "Moving the invoices to a queue",
          summary:
            "Invoices used to go out in one long request. Now each one is a job, and a slow one waits alone.",
          date: ~D[2026-03-04],
          author: "Ada Lovelace",
          tags: ["billing", "queues"]
        },
        %{
          id: 2,
          team: "Search",
          title: "Typos no longer hide a product",
          summary: "Search forgives one wrong letter per word.",
          date: ~D[2026-02-18],
          author: "Tom Becker",
          tags: ["search"]
        },
        %{
          id: 3,
          team: "Search",
          title:
            "A very long title that keeps going to show how a heading wraps onto a second and a third line",
          summary: nil,
          date: ~D[2026-01-30],
          author: "Priya Shah",
          tags: ["search", "design"]
        }
      ]
    )
  end

  def params(params, socket) do
    post = Enum.find(socket.assigns.posts, &(to_string(&1.id) == params["post"]))
    tag = if params["tag"] in ~w(billing search), do: params["tag"], else: "all"
    assign(socket, open: post && post.title, tag: tag)
  end
end
