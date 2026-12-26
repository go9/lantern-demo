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
          <.avatar><img src="/logo.svg" alt="Lantern" /></.avatar>
          """

  example :flush, "Logo", "Without a frame, for a mark that has a shape of its own.", ~S"""
  <.avatar :for={size <- ~w(sm md lg)} flush size={size}>
    <img src="/logo.svg" alt="Lantern" />
  </.avatar>
  """

  example :shapes, "Shapes and sizes", "Round for people, square for teams and projects.", ~S"""
  <.avatar :for={size <- ~w(xs sm md lg)} initials="PS" size={size} />
  <.avatar :for={size <- ~w(xs sm md lg)} initials="A" size={size} shape="square" />
  """

  example :group, "Several people", "They overlap, and a number stands for the rest.", ~S"""
  <.avatar_group label="Priya, Tom, Lena and 3 more" more={3}>
    <.avatar initials="PS" size="sm" />
    <.avatar initials="TB" size="sm" />
    <.avatar initials="LF" size="sm" />
  </.avatar_group>
  """
end
