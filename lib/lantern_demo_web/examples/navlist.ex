defmodule LanternDemoWeb.Examples.Navlist do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :links,
          "Links with a heading",
          "For the side of a page. The current page is marked.",
          ~S"""
          <.navlist heading="Account">
            <.navlink
              :for={{page, icon} <- [{"Profile", "pencil-square"}, {"Billing", "document"}, {"Sign-ins", "clock"}]}
              icon={icon}
              patch={"/components/navlist?page=#{page}"}
              active={page == @page}
            >
              {page}
            </.navlink>
          </.navlist>
          """

  example :group, "A group", "It opens by itself when the current page is in it.", ~S"""
  <.navlist aria-label="Help">
    <.navlink icon="folder">
      Guides
      <:item href="#example-group" active>First steps</:item>
      <:item href="#example-group">Import your data</:item>
    </.navlink>
    <.navlink icon="folder">
      Reference
      <:item href="#example-group">Attributes</:item>
      <:item href="#example-group">Events</:item>
    </.navlink>
  </.navlist>
  """

  example :button, "An action", "Without an address it is a button.", ~S"""
  <.navlist heading="Team">
    <.navlink href="#example-button" icon="folder">People</.navlink>
    <.navlink phx-click="invite" icon="plus">Invite someone</.navlink>
  </.navlist>
  """

  @keyboard [
    {"Tab", "Goes to the next link."},
    {"Enter", "Follows a link, or opens and closes a group."}
  ]
  @accessibility [
    "The heading names the navigation. Without one, set aria-label.",
    "The current page is announced, not only colored."
  ]

  def params(params, socket), do: assign(socket, page: params["page"] || "Profile")
end
