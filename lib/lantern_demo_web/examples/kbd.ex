defmodule LanternDemoWeb.Examples.Kbd do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "row"

  example(:keys, "Shortcut", "Name the keys. The first one becomes the symbol people know.", ~S"""
  <.kbd keys={[:command, "K"]} />
  <.kbd keys={["Shift", "Enter"]} />
  <.kbd keys="Esc" />
  """)

  example(:text, "In a sentence", "Tell people about a shortcut where they need it.", ~S"""
  <p>Press <.kbd keys={[:command, "K"]} size="xs" /> to search from any page.</p>
  """)

  example(:variants, "Variants and sizes", "Outline for text, ghost for menus.", ~S"""
  <.kbd :for={variant <- ~w(outline subtle solid ghost)} keys="Tab" variant={variant} />
  <.kbd :for={size <- ~w(xs sm md lg)} keys="F" size={size} />
  """)
end
