defmodule LanternDemoWeb.Examples.Harbour do
  @moduledoc "Six harbour lights on battery. Every control changes the forecast, on the server."
  use Phoenix.LiveComponent
  use LanternUI

  @now ~U[2026-12-22 18:00:00Z]
  @reserve 20

  # {label, share of the time the lamp is on}
  @rhythms %{
    "flashing" => {"Flashing", 0.2},
    "isophase" => {"Isophase", 0.5},
    "fixed" => {"Fixed", 1.0}
  }

  @lights [
    %{id: "gull-rock", name: "Gull Rock", battery: 78, brightness: 70, rhythm: "flashing"},
    %{id: "kestrel-point", name: "Kestrel Point", battery: 64, brightness: 65, rhythm: "fixed"},
    %{id: "long-ledge", name: "Long Ledge", battery: 91, brightness: 55, rhythm: "isophase"},
    %{id: "north-mole", name: "North Mole", battery: 83, brightness: 60, rhythm: "flashing"},
    %{id: "saltmarsh", name: "Saltmarsh", battery: 47, brightness: 65, rhythm: "isophase"},
    %{id: "tern-head", name: "Tern Head", battery: 88, brightness: 75, rhythm: "flashing"}
  ]

  def mount(socket) do
    lights = for light <- @lights, do: Map.merge(light, %{horn: false, lit: true})
    {:ok, assign(socket, lights: lights, scope: "all")}
  end

  def update(assigns, socket) do
    id = assigns[:light] || "kestrel-point"
    {:ok, socket |> assign(id: assigns.id, selected: id) |> forecast()}
  end

  def handle_event("scope", %{"tab" => scope}, socket),
    do: {:noreply, assign(socket, scope: scope)}

  def handle_event("rhythm", %{"tab" => rhythm}, socket) when is_map_key(@rhythms, rhythm),
    do: {:noreply, put_light(socket, %{rhythm: rhythm})}

  def handle_event("change", params, socket) do
    change = %{horn: params["horn"] == "true"}

    # The field is empty while someone retypes the number: keep the last one.
    change =
      case Integer.parse(params["brightness"]) do
        {brightness, _} -> Map.put(change, :brightness, brightness |> max(10) |> min(100))
        :error -> change
      end

    {:noreply, put_light(socket, change)}
  end

  def handle_event("toggle", _params, %{assigns: %{light: light}} = socket) do
    said = if light.lit, do: "taken out of service", else: "back in service"

    {:noreply,
     socket
     |> put_light(%{lit: !light.lit})
     |> LanternUI.close_dialog("harbour-off")
     |> LanternUI.send_toast(:success, "#{light.name} #{said}.")}
  end

  defp put_light(%{assigns: %{selected: id}} = socket, change) do
    socket
    |> update(:lights, fn lights ->
      Enum.map(lights, &if(&1.id == id, do: Map.merge(&1, change), else: &1))
    end)
    |> forecast()
  end

  defp forecast(%{assigns: %{lights: lights, selected: id}} = socket) do
    lights =
      for light <- lights, do: Map.put(light, :low, light |> curve() |> Enum.min_by(&elem(&1, 1)))

    light = Enum.find(lights, hd(lights), &(&1.id == id))

    full_power = %{light | rhythm: "fixed", brightness: 100, horn: false, lit: true}

    series = [
      %{label: "Fixed at 100%", color: "var(--before)", points: curve(full_power)},
      %{label: "Your settings", color: "var(--lantern-accent)", points: curve(light)}
    ]

    assign(socket, lights: lights, light: light, series: series)
  end

  # Battery charge for the next 24 hours. The lamp runs from 17:00 to 07:00 and the panel charges by day.
  defp curve(light) do
    {_, share} = @rhythms[light.rhythm]
    lamp = if light.lit, do: light.brightness * share * 0.055, else: 0
    horn = if light.lit and light.horn, do: 1.1, else: 0

    Enum.map_reduce(0..24, light.battery, fn n, battery ->
      time = DateTime.add(@now, n, :hour)
      change = if(time.hour in 7..16, do: 5 - abs(time.hour - 11.5), else: -lamp) - horn
      {{time, battery}, (battery + change) |> max(0.0) |> min(100.0)}
    end)
    |> elem(0)
  end

  defp low?(%{low: {_, percent}}), do: percent < @reserve
  defp percent(%{low: {_, percent}}), do: "#{round(percent)}%"
  defp rhythms, do: @rhythms
  defp shown(lights, "all"), do: lights
  defp shown(lights, "low"), do: Enum.filter(lights, &low?/1)

  defp state(%{lit: false}), do: {:cancelled, "neutral", "Out of service"}

  defp state(light) do
    if low?(light),
      do:
        {:in_progress, "warning",
         "Below reserve at #{Calendar.strftime(elem(light.low, 0), "%H:%M")}"},
      else: {:done, "success", "Lasts the night"}
  end
end
