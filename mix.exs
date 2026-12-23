defmodule LanternDemo.MixProject do
  use Mix.Project

  def project do
    [
      app: :lantern_demo,
      version: "0.1.0",
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps()
    ]
  end

  def application do
    [
      mod: {LanternDemo.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:lantern, github: "go9/lantern"},
      # lantern_ui from git at a pinned main sha (Zag widgets, page blocks, shadcn
      # preset, toast deck, row links). Repin when lantern-ui releases.
      {:lantern_ui,
       github: "go9/lantern-ui", ref: "74d9c9915ef446ba90d561029b62fc65357b9d27", override: true},
      {:lantern_s3, github: "go9/lantern-s3"},
      {:phoenix, "~> 1.8"},
      {:phoenix_live_view, "~> 1.1"},
      {:postgrex, "~> 0.17"},
      {:jason, "~> 1.0"},
      {:bandit, "~> 1.7"},
      {:req, "~> 0.5"},
      {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
      {:lazy_html, ">= 0.1.0", only: :test}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get", "assets.build", "lantern_demo.seed"],
      "assets.build": ["esbuild site"],
      "assets.deploy": ["esbuild site --minify", "phx.digest"]
    ]
  end
end
