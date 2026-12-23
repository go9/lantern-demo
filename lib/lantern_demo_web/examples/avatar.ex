defmodule LanternDemoWeb.Examples.Avatar do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example :initials, "Initials", "They always work, also before people add a picture.", ~S"""
  <.avatar initials="PS" />
  <.avatar initials="TB" />
  <.avatar initials="LF" />
  """

  example :image,
          "Picture",
          "Put an image inside. Give it a text when the name is not next to it.",
          ~S"""
          <.avatar><img src="/favicon.svg" alt="Lantern" /></.avatar>
          """

  example :shapes, "Shapes and sizes", "Round for people, square for teams and projects.", ~S"""
  <.avatar :for={size <- ~w(xs sm md lg)} initials="PS" size={size} />
  <.avatar :for={size <- ~w(xs sm md lg)} initials="A" size={size} shape="square" />
  """
end
