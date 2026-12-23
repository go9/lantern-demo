defmodule LanternDemoWeb.GuidesLive do
  @moduledoc "The guides at `/docs/:section/:page`. `Catalog` lists them."
  use Phoenix.LiveView
  use LanternUI

  import LanternDemoWeb.Site.Code
  import LanternDemoWeb.Site.Shell

  alias LanternDemoWeb.Site.Catalog

  @colors [
    {"Surfaces", ~w(surface surface-raised surface-sunken surface-hover)},
    {"Text", ~w(fg fg-muted fg-subtle)},
    {"Borders", ~w(border border-strong)},
    {"Brand", ~w(primary primary-fg secondary secondary-fg accent accent-soft accent-fg)},
    {"Status", ~w(success warning danger info)},
    {"Charts", ~w(chart-1 chart-2 chart-3 chart-4 chart-5 chart-6)}
  ]

  def mount(_params, _session, socket), do: {:ok, socket}

  def handle_params(_params, uri, socket) do
    path = URI.parse(uri).path

    case Enum.find(Catalog.pages(), &(&1.path == path)) do
      nil -> {:noreply, push_navigate(socket, to: "/components")}
      guide -> {:noreply, assign(socket, guide: guide, page_title: "#{guide.name} · Lantern")}
    end
  end

  def render(assigns) do
    ~H"""
    <.shell current={@guide.path}>
      <article class="component">
        <h1>{@guide.name}</h1>
        <p class="lede">{@guide.summary}</p>
        <.guide path={@guide.path} />
      </article>
    </.shell>
    """
  end

  defp guide(%{path: "/docs/getting-started/installation"} = assigns) do
    ~H"""
    <section>
      <h2>1. Add the dependency</h2>
      <p>Add Lantern to <code>mix.exs</code> and run <code>mix deps.get</code>.</p>
      <div class="example"><.code id="install-deps" source={~S'{:lantern_ui, "~> 0.10"}'} /></div>
    </section>
    <section>
      <h2>2. Load the styles and the hooks</h2>
      <p>Your app's own Tailwind and esbuild read them from <code>deps</code>.</p>
      <div class="example">
        <.code
          id="install-css"
          source={~S'''
          /* assets/css/app.css, after @import "tailwindcss" */
          @import "../../deps/lantern_ui/priv/static/lantern_ui_theme.css";
          @import "../../deps/lantern_ui/priv/static/lantern_ui.css";
          '''}
        />
        <.code
          id="install-js"
          source={~S'''
          // assets/js/app.js
          import LanternUIHooks from "../../deps/lantern_ui/priv/static/lantern_ui_hooks.js"

          // add ...LanternUIHooks to the hooks your LiveSocket already has
          hooks: {...colocatedHooks, ...LanternUIHooks},
          '''}
        />
      </div>
    </section>
    <section>
      <h2>3. Import the components</h2>
      <p>
        A new Phoenix app defines some of the same names in <code>CoreComponents</code>. Leave those
        out here and call them by their full name.
      </p>
      <div class="example">
        <.code
          id="install-use"
          source={~S'''
          # lib/my_app_web.ex, in html_helpers, below import MyAppWeb.CoreComponents
          use LanternUI, except: [button: 1, icon: 1, input: 1, table: 1, translate_error: 1]

          # in a template
          <LanternUI.Components.Button.button>Save</LanternUI.Components.Button.button>
          '''}
        />
      </div>
    </section>
    <section>
      <h2>4. Add the theme</h2>
      <p>Put it once in the <code>head</code> of <code>root.html.heex</code>. It turns on dark mode.</p>
      <div class="example">
        <.code id="install-theme" source="<LanternUI.Components.Theme.theme />" />
      </div>
    </section>
    """
  end

  defp guide(%{path: "/docs/getting-started/ai"} = assigns) do
    ~H"""
    <section>
      <h2>Install into your app</h2>
      <p>
        Copies the skill <code>lantern-page</code> for Claude and other agents, and writes a few
        rules into your <code>AGENTS.md</code>.
      </p>
      <div class="example"><.code id="ai-install" source="mix lantern.install_skills" /></div>
    </section>
    <section>
      <h2>Start from what is there</h2>
      <p>
        The first command lists your components and those of Lantern in <code>COMPONENTS.md</code>.
        The second writes a page that works, with a test: a list, a detail page, settings or a
        dashboard.
      </p>
      <div class="example">
        <.code
          id="ai-start"
          source={~S'''
          mix lantern.inventory
          mix lantern.gen.page list Orders
          '''}
        />
      </div>
    </section>
    <section>
      <h2>Check the result</h2>
      <p>
        Fails on raw colors, hand-made tables and buttons, and names of components or attributes
        that do not exist, and suggests the right name. It also finds a title that is there twice, a
        card in a card and two solid buttons.
      </p>
      <div class="example"><.code id="ai-lint" source="mix lantern.lint" /></div>
    </section>
    <section>
      <h2>Rules agents follow</h2>
      <ul>
        <li>Build with Lantern components in HEEx, never with a JavaScript component library.</li>
        <li>Use <code>table</code>, <code>data_table</code> and <code>button</code> where they fit.</li>
        <li>Use Lantern's tokens for every color and size.</li>
        <li>Show one flat list with a status column and a filter, never a heading above rows.</li>
        <li>Put the title and the actions of a page in its header, once.</li>
        <li>Use tabs for views of one thing. Different things are different pages.</li>
      </ul>
    </section>
    <section>
      <h2>For a model without your code</h2>
      <p>
        <.link href="https://github.com/go9/lantern-ui/blob/main/llms.txt">llms.txt</.link>
        says which page to build from which parts.
        <.link href="https://github.com/go9/lantern-ui/blob/main/llms-full.txt">llms-full.txt</.link>
        has every component with its attributes.
      </p>
    </section>
    """
  end

  defp guide(%{path: "/docs/foundations/colors"} = assigns) do
    assigns = assign(assigns, groups: @colors)

    ~H"""
    <section>
      <h2>Change a color</h2>
      <p>Set the token once and every component follows, in light and in dark.</p>
      <div class="example">
        <.code
          id="colors-change"
          source={~S'''
          :root { --lantern-accent: #2563eb; }
          .dark { --lantern-accent: #60a5fa; }
          '''}
        />
      </div>
    </section>
    <section :for={{group, names} <- @groups}>
      <h2>{group}</h2>
      <ul class="swatches">
        <li :for={name <- names}>
          <span style={"background: var(--lantern-#{name})"}></span><code>--lantern-{name}</code>
        </li>
      </ul>
    </section>
    """
  end

  defp guide(%{path: "/docs/foundations/typography"} = assigns) do
    ~H"""
    <section>
      <h2>Families</h2>
      <p>System fonts by default, so nothing has to load. Set the tokens to use your own.</p>
      <dl class="scale">
        <div :for={name <- ~w(font font-brand font-mono)}>
          <dt><code>--lantern-{name}</code></dt>
          <dd style={"font-family: var(--lantern-#{name})"}>Invoice 1047 is paid</dd>
        </div>
      </dl>
    </section>
    <section>
      <h2>Sizes</h2>
      <dl class="scale">
        <div :for={
          {name, use} <- [
            {"text", "Controls and body text"},
            {"text-sm", "Help text and table details"},
            {"text-meta", "Dates and counts"},
            {"text-caption", "Labels above a group"},
            {"text-mono-meta", "Ids and codes"}
          ]
        }>
          <dt><code>--lantern-{name}</code></dt>
          <dd style={"font-size: var(--lantern-#{name})"}>{use}</dd>
        </div>
      </dl>
    </section>
    """
  end

  defp guide(%{path: "/docs/foundations/spacing"} = assigns) do
    ~H"""
    <section>
      <h2>Space</h2>
      <dl class="scale">
        <div :for={name <- ~w(xs sm md lg)}>
          <dt><code>--lantern-space-{name}</code></dt>
          <dd><span class="bar" style={"width: var(--lantern-space-#{name})"}></span></dd>
        </div>
      </dl>
    </section>
    <section>
      <h2>Corners</h2>
      <dl class="scale">
        <div :for={name <- ~w(sm md lg)}>
          <dt><code>--lantern-radius-{name}</code></dt>
          <dd><span class="corner" style={"border-radius: var(--lantern-radius-#{name})"}></span></dd>
        </div>
      </dl>
    </section>
    <section>
      <h2>Density</h2>
      <p>Compact is the default. Set comfortable on any element for taller controls and larger text.</p>
      <div class="example">
        <div class="stage row">
          <div :for={density <- [nil, "comfortable"]} data-lantern-density={density}>
            <.button>{density || "default"}</.button>
          </div>
        </div>
        <.code
          id="density"
          source={~S'''
          <div data-lantern-density="comfortable">
            <.button>comfortable</.button>
          </div>
          '''}
        />
      </div>
    </section>
    """
  end
end
