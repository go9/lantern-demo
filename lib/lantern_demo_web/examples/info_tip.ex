defmodule LanternDemoWeb.Examples.InfoTip do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :label,
          "After a word",
          "For what few people need to read. What everybody needs is a line of text.",
          ~S"""
          <span>Roles <.info_tip id="about-roles" label="About roles">An owner can delete the project. An editor can change everything else.</.info_tip></span>
          """

  @keyboard [{["Enter"], "Open or close it."}, {["Esc"], "Close it."}]
  @accessibility ["It opens with a press, so it works by touch, and the text can hold a link."]
end
