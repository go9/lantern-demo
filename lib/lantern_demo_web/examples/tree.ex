defmodule LanternDemoWeb.Examples.Tree do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  example :files,
          "Files",
          "The server keeps the open file and the open folders. Pass t to every item.",
          ~S"""
          <.tree
            :let={t}
            id="files"
            label="Files"
            current_id={@current}
            expanded_ids={@open}
            on_select="select"
            on_toggle="toggle"
          >
            <.tree_item tree={t} id="lib" label="lib">
              <:icon><.icon name="folder" /></:icon>
              <.tree_item tree={t} id="orders.ex" label="orders.ex" />
              <.tree_item tree={t} id="refunds.ex" label="refunds.ex" />
            </.tree_item>
            <.tree_item tree={t} id="test" label="test">
              <:icon><.icon name="folder" /></:icon>
              <.tree_item tree={t} id="orders_test.exs" label="orders_test.exs" />
            </.tree_item>
            <.tree_item tree={t} id="mix.exs" label="mix.exs" />
          </.tree>
          <p>Open: {@current}</p>
          """

  example :choose,
          "Choose from it",
          "A folder follows its files: on, off or mixed. The browser remembers what was open.",
          ~S"""
          <.tree
            :let={t}
            id="included"
            label="Files to include"
            expanded_ids={@folders}
            on_toggle="toggle-folder"
            on_check="include"
            remember="demo-included"
          >
            <.tree_item
              :for={{folder, files} <- [{"guides", ~w(start.md themes.md)}, {"notes", ~w(ideas.md)}]}
              tree={t}
              id={folder}
              label={folder}
              checked={checked(files, @included)}
            >
              <:trailing width="3rem">{length(files)}</:trailing>
              <.tree_item
                :for={file <- files}
                tree={t}
                id={file}
                label={file}
                mono
                checked={file in @included}
              >
                <:trailing>
                  <.button size="icon-xs" variant="ghost" label={"Open #{file}"} phx-click="open" reveal>
                    <.icon name="arrow-up-right" />
                  </.button>
                </:trailing>
                <:trailing width="3rem">4 KB</:trailing>
              </.tree_item>
            </.tree_item>
          </.tree>
          """

  example :status,
          "Status at the end",
          "A count or a state. An error also needs words, not only its color.",
          ~S"""
          <.tree
            :let={t}
            id="services"
            label="Services"
            current_id={@service}
            expanded_ids={@regions}
            on_select="select-service"
            on_toggle="toggle-region"
          >
            <.tree_item tree={t} id="frankfurt" label="Frankfurt">
              <:trailing>2</:trailing>
              <.tree_item tree={t} id="frankfurt-web" label="web" />
              <.tree_item tree={t} id="frankfurt-api" label="api" state="error">
                <:trailing>Failed</:trailing>
              </.tree_item>
            </.tree_item>
            <.tree_item tree={t} id="paris" label="Paris" disabled>
              <:trailing>Off</:trailing>
            </.tree_item>
          </.tree>
          """

  example :empty, "Empty", "Say what will be here.", ~S"""
  <.tree id="attachments" label="Attachments">
    <:empty>No files yet.</:empty>
  </.tree>
  """

  @keyboard [
    {["↓"], "Go to the next visible item."},
    {["→"], "Open the folder, or go to its first item."},
    {["←"], "Close the folder, or go to its parent."},
    {["Enter"], "Choose the item, or follow its link."},
    {["Space"], "Turn its checkbox on or off."}
  ]

  def init(socket),
    do:
      assign(socket,
        folders: ["guides"],
        included: ["start.md"],
        current: "orders.ex",
        open: ["lib"],
        service: "frankfurt-web",
        regions: ["frankfurt"]
      )

  def handle_event("select", %{"id" => id}, socket), do: {:noreply, assign(socket, current: id)}

  def handle_event("toggle", params, socket),
    do: {:noreply, update(socket, :open, &toggle(&1, params))}

  def handle_event("toggle-folder", params, socket),
    do: {:noreply, update(socket, :folders, &toggle(&1, params))}

  def handle_event("include", %{"id" => id, "checked" => on?}, socket) do
    ids = Map.get(%{"guides" => ~w(start.md themes.md), "notes" => ~w(ideas.md)}, id, [id])
    {:noreply, update(socket, :included, &if(on?, do: Enum.uniq(&1 ++ ids), else: &1 -- ids))}
  end

  def handle_event("select-service", %{"id" => id}, socket),
    do: {:noreply, assign(socket, service: id)}

  def handle_event("toggle-region", params, socket),
    do: {:noreply, update(socket, :regions, &toggle(&1, params))}

  defp checked(files, included) do
    case Enum.count(files, &(&1 in included)) do
      0 -> false
      n when n == length(files) -> true
      _ -> :mixed
    end
  end

  defp toggle(ids, %{"id" => id, "expanded" => true}), do: Enum.uniq([id | ids])
  defp toggle(ids, %{"id" => id}), do: List.delete(ids, id)
end
