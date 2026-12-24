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
