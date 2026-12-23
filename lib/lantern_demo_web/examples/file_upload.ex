defmodule LanternDemoWeb.Examples.FileUpload do
  @moduledoc false
  use LanternDemoWeb.Site.Example, stage: "narrow"

  import Phoenix.LiveView, only: [allow_upload: 3, cancel_upload: 3, consume_uploaded_entries: 3]

  example :photos,
          "Several files",
          "Drop files, choose them, or paste a screenshot. This page keeps no files.",
          ~S"""
          <form id="photos-form" phx-change="validate" phx-submit="save">
            <.stack gap="md">
              <.file_upload upload={@uploads.photos} on_cancel="cancel-photo" label="Photos" />
              <div><.button variant="solid">Save photos</.button></div>
            </.stack>
          </form>
          """

  example :retry,
          "When the connection breaks",
          "Here every first try fails halfway. The button sends the same file again.",
          ~S"""
          <form id="retry-form" phx-change="validate">
            <.file_upload upload={@uploads.backup} on_cancel="cancel-backup" label="Backup" />
          </form>
          """

  example :single,
          "One file, your own words",
          "The text in the area and the errors can be yours.",
          ~S"""
          <form id="contract-form" phx-change="validate">
            <.file_upload
              upload={@uploads.contract}
              on_cancel="cancel-contract"
              label="Contract"
              help_text="A signed PDF, 1 MB at most"
              error_text={fn error -> if error == :not_accepted, do: "Only a PDF, please." end}
            >
              Drop the contract here
            </.file_upload>
          </form>
          """

<<<<<<< HEAD
  example :button, "Only a button", "For one more file where an area is too much.", ~S"""
  <form id="logo-form" phx-change="validate">
    <.file_upload upload={@uploads.logo} on_cancel="cancel-logo" variant="button">
      Upload a logo
    </.file_upload>
  </form>
  """
=======
  example :wrap,
          "A list that takes files",
          "Drag files over the list and it says so. The button opens the dialog of your computer.",
          ~S"""
          <form id="papers-form" phx-change="validate"></form>
          <.file_upload
            variant="wrap"
            form="papers-form"
            upload={@uploads.papers}
            on_cancel="cancel-paper"
            label="Papers"
          >
            <.list_rows label="Papers">
              <.list_row :for={name <- ~w(Lease.pdf Insurance.pdf Plan.png)} title={name} />
              <:footer>
                <.button size="sm" phx-click={JS.dispatch("click", to: "##{@uploads.papers.ref}")}>Upload</.button>
              </:footer>
            </.list_rows>
          </.file_upload>
          """
>>>>>>> 23ac081 (Board page, progress in parts, a list that takes files)

  @keyboard [
    {["Enter"], "On the area: open the dialog of your computer to choose files."},
    {["Ctrl", "V"], "Add the files you copied, from anywhere on the page."}
  ]
  @accessibility [
    "A screen reader hears how many files are done, and what went wrong.",
    "Each button says which file it is for."
  ]

  def init(%{assigns: %{uploads: %{photos: _}}} = socket), do: socket

  def init(socket) do
    socket
    |> allow(:photos, accept: ~w(image/*), max_entries: 5)
    |> allow(:backup, accept: :any, max_entries: 3)
<<<<<<< HEAD
    |> allow(:logo, accept: ~w(image/*), max_entries: 1)
=======
    |> allow(:papers, accept: :any, max_entries: 5)
>>>>>>> 23ac081 (Board page, progress in parts, a list that takes files)
    |> allow(:contract, accept: ~w(.pdf), max_entries: 1, max_file_size: 1_000_000)
  end

  defp allow(socket, name, opts) do
    # The uploader in the browser only counts to 100: no file leaves it.
    presign = fn _entry, socket -> {:ok, %{uploader: "Demo", fail: name == :backup}, socket} end
    allow_upload(socket, name, [auto_upload: true, external: presign] ++ opts)
  end

  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("cancel-photo", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :photos, ref)}

  def handle_event("cancel-backup", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :backup, ref)}

<<<<<<< HEAD
  def handle_event("cancel-logo", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :logo, ref)}
=======
  def handle_event("cancel-paper", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :papers, ref)}
>>>>>>> 23ac081 (Board page, progress in parts, a list that takes files)

  def handle_event("cancel-contract", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :contract, ref)}

  def handle_event("save", _params, socket) do
    names =
      consume_uploaded_entries(socket, :photos, fn _meta, entry -> {:ok, entry.client_name} end)

    {:noreply, LanternUI.send_toast(socket, :success, "Saved #{length(names)} photos")}
  end
end
