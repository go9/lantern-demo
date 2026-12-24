defmodule LanternDemoWeb.Examples.Pagination do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :pages,
          "Pages",
          "You turn a page number into an address. The page change is a patch.",
          ~S"""
          <.pagination
            meta={@meta}
            patch_fn={&"/components/pagination?#{Plug.Conn.Query.encode(&1)}"}
          />
          <p>
            Tickets {@meta.page_size * (@meta.current_page - 1) + 1} to {min(
              @meta.page_size * @meta.current_page,
              248
            )}
          </p>
          """

  example :short, "Without the page size", "Hide the size when there is only one.", ~S"""
  <.pagination
    meta={@meta}
    patch_fn={&"/components/pagination?#{Plug.Conn.Query.encode(&1)}"}
    show_page_size={false}
  />
  """

  example :siblings, "More page numbers", "Show more neighbours when people jump around.", ~S"""
  <.pagination
    meta={@meta}
    patch_fn={&"/components/pagination?#{Plug.Conn.Query.encode(&1)}"}
    show_page_size={false}
    sibling_count={3}
  />
  """

  example :simple, "In a small place", "Only back, on, and where people are.", ~S"""
  <.pagination
    variant="simple"
    meta={@meta}
    patch_fn={&"/components/pagination?#{Plug.Conn.Query.encode(&1)}"}
  />
  """

  def params(params, socket) do
    size = number(params["page_size"], 10, 100)
    pages = ceil(248 / size)
    page = number(params["page"], 1, pages)

    assign(socket,
      meta: %{current_page: page, total_pages: pages, page_size: size, total_count: 248}
    )
  end

  defp number(text, default, max) do
    case Integer.parse(text || "") do
      {n, ""} when n in 1..max//1 -> n
      _ -> default
    end
  end
end
