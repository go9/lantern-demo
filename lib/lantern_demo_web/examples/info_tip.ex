defmodule LanternDemoWeb.Examples.InfoTip do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :label,
          "After a word",
          "For what few people need to read. What everybody needs is a line of text.",
          ~S"""
          <span>Roles <.info_tip id="about-roles" label="About roles">An owner can delete the project. An editor can change everything else.</.info_tip></span>
          """

  example :link, "With a link", "The text can hold a link or a second line.", ~S"""
  <span>Retries <.info_tip id="about-retries" label="About retries">We try five times in one hour. <a href="/components/alert">What happens then</a></.info_tip></span>
  """

  example :column, "In the head of a table", "For a number whose name does not say it all.", ~S"""
  <.table>
    <.table_head>
      <:col>Page</:col>
      <:col numeric>Bounce rate <.info_tip id="about-bounce" label="About the bounce rate">Visits that ended on the page where they started.</.info_tip></:col>
    </.table_head>
    <.table_body>
      <.table_row>
        <:cell>Pricing</:cell>
        <:cell numeric>38%</:cell>
      </.table_row>
    </.table_body>
  </.table>
  """

  @keyboard [{["Enter"], "Open or close it."}, {["Esc"], "Close it."}]
  @accessibility ["It opens with a press, so it works by touch, and the text can hold a link."]
end
