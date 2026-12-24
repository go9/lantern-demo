defmodule LanternDemoWeb.AgentLive do
  @moduledoc "The first page of the agent components: `ChatLive` in a frame, and its code."
  use Phoenix.LiveView
  use LanternUI

  import LanternDemoWeb.Site.Code
  import LanternDemoWeb.Site.Shell

  alias LanternDemoWeb.Site.Catalog
  alias Phoenix.LiveView.JS

  @chat Path.join(__DIR__, "chat_live.ex")
  @assistant Path.join(__DIR__, "shop_assistant.ex")
  @external_resource @chat
  @external_resource @assistant
  @chat_source File.read!(@chat)
  @assistant_source File.read!(@assistant)

  def mount(_params, _session, socket), do: {:ok, assign(socket, page_title: "Agent · Lantern")}

  def handle_params(params, _uri, socket),
    do: {:noreply, assign(socket, look: if(params["look"] == "beautiful", do: "beautiful"))}

  def render(assigns) do
    assigns = assign(assigns, chat: @chat_source, assistant: @assistant_source)

    ~H"""
    <.shell current="/agent" look={@look}>
      <article class="component">
        <h1>Agent</h1>
        <p class="lede">
          Components for apps where people work with an AI agent: what it does, what it asks and
          what it answers. Your LiveView keeps the state, with the model you like.
        </p>
        <.tabs_list
          id="look"
          class="look"
          role="radiogroup"
          aria-label="Look"
          active_tab={@look || "lantern"}
        >
          <:tab name="lantern" phx-click={JS.patch("/agent")}>Lantern</:tab>
          <:tab name="beautiful" phx-click={JS.patch("/agent?look=beautiful")}>Beautiful</:tab>
        </.tabs_list>

        <section id="example">
          <h2>See them work together</h2>
          <p>
            Pick a question, stop an answer, say no to the refund. The answers are scripted and the
            shop is made up. No model is asked, and nothing you write is kept.
          </p>
          <div class="example">
            <iframe
              class="conversation"
              src={"/agent/chat#{@look && "?look=#{@look}"}"}
              title="Conversation with the shop assistant"
            />
          </div>
        </section>

        <section id="code">
          <h2>The code</h2>
          <p>
            One LiveView, for any model that streams. It needs
            <.link href="https://hexdocs.pm/mdex">MDEx</.link> for the Markdown, and a height for the
            chat in your CSS.
          </p>
          <div class="example"><.code id="code-chat" language="elixir" source={@chat} /></div>
          <h3>The part to replace</h3>
          <p>
            The script behind the three answers. Call your model here, and hand over each thing as
            soon as you have it.
          </p>
          <details>
            <summary>Show the script</summary>
            <div class="example">
              <.code id="code-assistant" language="elixir" source={@assistant} />
            </div>
          </details>
        </section>

        <section id="parts">
          <h2>The parts</h2>
          <ul class="pages">
            <li :for={part <- parts()}>
              <.link navigate={part.path <> if(@look, do: "?look=#{@look}", else: "")}>{part.name}</.link>
              <span>{part.summary}</span>
            </li>
          </ul>
        </section>

        <section id="install">
          <h2>Install</h2>
          <p>
            They come with Lantern and load on their own. First
            <.link navigate="/docs/getting-started/installation">install Lantern</.link>, then add:
          </p>
          <div class="example">
            <.code
              id="install-css"
              source={~S'''
              /* assets/css/app.css, after lantern_ui.css */
              @import "../../deps/lantern_ui/priv/static/lantern_ui_agent.css";
              /* only for data-lantern-theme="beautiful" */
              @import "../../deps/lantern_ui/priv/static/lantern_ui_preset_beautiful.css";
              '''}
            />
            <.code
              id="install-js"
              source={~S'''
              // assets/js/app.js
              import AgentHooks from "../../deps/lantern_ui/priv/static/lantern_ui_agent.js"

              hooks: {...colocatedHooks, ...LanternUIHooks, ...AgentHooks},
              '''}
            />
            <.code
              id="install-use"
              language="elixir"
              source={~S'''
              # lib/my_app_web.ex, in html_helpers, below use LanternUI
              use LanternUI.Agent
              '''}
            />
          </div>
        </section>
      </article>
    </.shell>
    """
  end

  defp parts, do: for({"Agent", parts} <- Catalog.purposes(), part <- parts, do: part)
end
