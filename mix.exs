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
      # lantern_ui from git, at a pinned sha. Repin when
      # lantern-ui releases it.
      {:lantern_ui,
       github: "go9/lantern-ui", ref: "9a6b1d30794ca29eaa14428aeb079ffc788cf21d", override: true},
      # The slot names of lantern_ui 0.13. Back to a release when lantern_s3 has them.
      {:lantern_s3, github: "go9/lantern-s3", ref: "c4b37991b0e59067b1e738acc1b6ed58379f1c07"},
      {:phoenix, "~> 1.8"},
      {:phoenix_live_view, "~> 1.1"},
      {:postgrex, "~> 0.17"},
      {:jason, "~> 1.0"},
      {:bandit, "~> 1.7"},
      {:req, "~> 0.5"},
      {:mdex, "~> 0.15"},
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
