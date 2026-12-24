defmodule LanternDemoWeb.ErrorHTML do
  use Phoenix.Component

  alias LanternDemoWeb.Endpoint

  def render(template, assigns) do
    assigns = Map.put(assigns, :title, title(template))

    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>{@title} · Lantern</title>
        <link rel="stylesheet" href={Endpoint.static_path("/assets/css/site.css")} />
      </head>
      <body>
        <main class="intro">
          <h1>{@title}</h1>
          <p><a href="/components">See all components</a></p>
        </main>
      </body>
    </html>
    """
  end

  defp title("404" <> _), do: "This page does not exist"
  defp title(_), do: "Something went wrong"
end
