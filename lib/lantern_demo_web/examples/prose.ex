defmodule LanternDemoWeb.Examples.Prose do
  @moduledoc false
  use LanternDemoWeb.Site.Example

  example :text,
          "Rendered text",
          "Headings, lists, quotes, code and tables, as they come out of Markdown.",
          ~S"""
          <.prose>
            <h2>Returns</h2>
            <p>Send it back within <strong>30 days</strong>. See <a href="/components/prose">the rules</a>.</p>
            <ul>
              <li>Unused</li>
              <li>With the receipt</li>
            </ul>
            <blockquote><p>We pay the postage.</p></blockquote>
            <pre><code>mix returns.import june.csv</code></pre>
            <table>
              <thead><tr><th>Country</th><th>Days</th></tr></thead>
              <tbody><tr><td>Italy</td><td>14</td></tr><tr><td>Norway</td><td>30</td></tr></tbody>
            </table>
          </.prose>
          """

  example :steps,
          "Steps on a line",
          "For instructions that people follow one by one. Only a list with data-steps looks like this.",
          ~S"""
          <.prose>
            <ol data-steps>
              <li>
                <h3>Connect the printer</h3>
                <p>Plug it in, turn it on, and wait until the light is <strong>green</strong>.</p>
              </li>
              <li>
                <h3>Add it to the shop</h3>
                <p>Run this on the computer beside it:</p>
                <pre><code>mix printer.add front-desk</code></pre>
              </li>
              <li>
                <h3>Print a test page</h3>
                <p>Hold the button for three seconds. Nothing comes out? See <a href="/components/prose">what the light says</a>.</p>
              </li>
            </ol>
          </.prose>
          """

  example :small, "Small", "For comments and side panels.", ~S"""
  <.prose size="sm">
    <p>Two things are left:</p>
    <ul>
      <li><input type="checkbox" checked disabled aria-label="Done" /> Photos</li>
      <li><input type="checkbox" disabled aria-label="Not done" /> Prices</li>
    </ul>
  </.prose>
  """

  example :narrow,
          "In a narrow place",
          "Long words break, and a wide table scrolls by itself.",
          ~S"""
          <.card style="max-width: 18rem">
            <.prose size="sm">
              <p>The file is at https://acme.test/files/2026/december/price-list-for-the-spring.csv</p>
              <table>
                <tbody>
                  <tr>
                    <td>SKU-1047</td>
                    <td>Cotton shirt, blue</td>
                    <td>In the warehouse in Turin</td>
                  </tr>
                </tbody>
              </table>
            </.prose>
          </.card>
          """
end
