defmodule LanternDemoWeb.Examples.ChatList do
  @moduledoc false
  use LanternDemoWeb.Site.Example, framed: [:bars]

  example :bars,
          "Menu and chats side by side",
          "One bar is open and the other a strip. The button on the strip and ⌘B swap them, and the page never moves. On a phone it is one menu, with the start page first and the chats below. The example runs in its own frame.",
          ~S"""
          <.app_shell id="studio" toggle_key="b" collapsed>
            <:brand></:brand>
            <:header>{@chat || @page}</:header>
            <:sidebar_header>
              <.nav_item label="Studio" phx-click="page" phx-value-name="Today">
                <:leading><.avatar size="xs" shape="square" initials="S" /></:leading>
              </.nav_item>
            </:sidebar_header>
            <:sidebar>
              <.nav_group>
                <.nav_item
                  :for={
                    {page, icon} <- [
                      {"Overview", "squares-2x2"},
                      {"Today", "sparkles"},
                      {"Work", "list-bullet"}
                    ]
                  }
                  label={page}
                  icon={icon}
                  active={!@chat && page == @page}
                  badge={if page == "Today", do: 6}
                  badge_color="danger"
                  style={page == "Today" && "order: -1"}
                  phx-click="page"
                  phx-value-name={page}
                />
              </.nav_group>
            </:sidebar>
            <:sidebar>
              <.nav_group label="Workspace">
                <.nav_item
                  :for={{page, icon} <- [{"People", "user"}, {"Settings", "adjustments-horizontal"}]}
                  label={page}
                  icon={icon}
                  active={!@chat && page == @page}
                  phx-click="page"
                  phx-value-name={page}
                />
              </.nav_group>
            </:sidebar>
            <:sidebar_footer>
              <.nav_item label="Priya Shah" phx-click="account">
                <:leading><.avatar size="xs" shape="square" initials="PS" /></:leading>
                <:trailing><.icon name="chevron-up-down" /></:trailing>
              </.nav_item>
            </:sidebar_footer>
            <:second_sidebar label="Chats">
              <.chat_list
                id="chats"
                on_search="find-chats"
                no_results_text={"No chat is called “#{@query}”."}
                count={length(@chats) + length(@questions)}
              >
                <:actions>
                  <.dropdown id="chat-settings" placement="bottom-end">
                    <:toggle>
                      <.button
                        size="icon-sm"
                        variant="ghost"
                        color="neutral"
                        aria-label="Chat settings"
                        title="Chat settings"
                      >
                        <.icon name="adjustments-horizontal" />
                      </.button>
                    </:toggle>
                    <.dropdown_button phx-click="messages">Agent messages</.dropdown_button>
                    <.dropdown_button phx-click="apps">Connected apps</.dropdown_button>
                  </.dropdown>
                </:actions>
                <:new
                  label="New chat"
                  on_click={JS.push("open", value: %{title: "New chat"})}
                  active={@chat == "New chat"}
                />
                <:pinned>
                  <.nav_item
                    label="Today"
                    icon="sparkles"
                    badge={6}
                    badge_color="danger"
                    active={!@chat && @page == "Today"}
                    phx-click="page"
                    phx-value-name="Today"
                  />
                </:pinned>
                <.nav_group>
                  <.chat_item
                    :for={chat <- @chats}
                    id={chat.id}
                    label={chat.title}
                    status={chat.status}
                    done={chat[:done]}
                    total={chat[:total]}
                    active={chat.title == @chat}
                    href={"#" <> chat.id}
                    phx-click="open"
                    phx-value-title={chat.title}
                  >
                    <:subnav :if={chat[:workers]}>
                      <.chat_item
                        :for={worker <- chat.workers}
                        label={worker.title}
                        status={worker.status}
                        active={worker.title == @chat}
                        href="#worker"
                        phx-click="open"
                        phx-value-title={worker.title}
                      />
                    </:subnav>
                  </.chat_item>
                </.nav_group>
                <.nav_group :if={@questions != []} label="Your own questions">
                  <.chat_item
                    :for={{id, title} <- @questions}
                    id={id}
                    label={title}
                    active={title == @chat}
                    phx-click="open"
                    phx-value-title={title}
                  >
                    <:leading><.icon name="chat-bubble-left" /></:leading>
                    <:action label={"Rename #{title}"} icon="pencil-square" phx-click="rename" />
                    <:action label={"Delete #{title}"} icon="trash" phx-click="delete" phx-value-id={id} />
                  </.chat_item>
                </.nav_group>
                <:footer>
                  <.nav_link label="3 wait in other projects" icon="folder" phx-click="projects" />
                  <.nav_link label="Log" icon="clock" phx-click="log" />
                </:footer>
              </.chat_list>
            </:second_sidebar>
            <p>The page.</p>
          </.app_shell>
          """

  example :items,
          "What a row says",
          "The ring fills with the tasks. A dot means that the chat needs you, and it turns while the chat works. Over 999 tasks the number is a percentage.",
          ~S"""
          <nav aria-label="Chats" class="lui-chat-list" style="max-width: 256px; padding-left: 8px">
            <.chat_item label="Website" status="waiting" done={11} total={28} href="#chat" />
            <.chat_item label="Billing" status="working" done={7} total={27} href="#chat" />
            <.chat_item label="Import of old orders" done={1204} total={12480} href="#chat" />
            <.chat_item label="How does login work?" href="#chat">
              <:leading><.icon name="chat-bubble-left" /></:leading>
            </.chat_item>
          </nav>
          """

  example :ring,
          "The ring by itself",
          "The large one has room for letters. Its color says that the chat needs you.",
          ~S"""
          <div style="display: flex; align-items: center; gap: 12px">
            <.chat_ring label="Tasks done" done={11} total={28} />
            <.chat_ring label="Tasks done, needs you" status="waiting" done={11} total={28} />
            <.chat_ring label="Working" status="working" />
            <.chat_ring label="Website" size="lg" done={11} total={28}>WE</.chat_ring>
            <.chat_ring label="Beta app, needs you" size="lg" status="waiting" done={11} total={28}>
              BA
            </.chat_ring>
            <.chat_ring label="Billing, working" size="lg" status="working" done={7} total={27}>
              BI
            </.chat_ring>
          </div>
          """

  @chats [
    %{id: "chat-project", title: "Whole project", status: "waiting"},
    %{id: "chat-beta", title: "Beta app shell", status: "waiting", done: 11, total: 28},
    %{
      id: "chat-tickets",
      title: "Tickets table",
      status: "waiting",
      done: 8,
      total: 24,
      workers: [%{title: "Table component", status: "working"}]
    },
    %{id: "chat-search", title: "Search v2", status: "idle", done: 9, total: 26},
    %{
      id: "chat-reports",
      title: "Reports page",
      status: "working",
      done: 7,
      total: 27,
      workers: [%{title: "Sales timeline", status: "working"}]
    }
  ]
  @questions [
    {"question-1", "Where are webhooks retried?"},
    {"question-2", "How does login work?"}
  ]

  def init(socket),
    do:
      assign(socket,
        page: "Today",
        chat: "Beta app shell",
        query: "",
        chats: @chats,
        questions: @questions
      )

  def handle_event("page", %{"name" => page}, socket),
    do: {:noreply, assign(socket, page: page, chat: nil)}

  def handle_event("open", %{"title" => title}, socket),
    do: {:noreply, assign(socket, chat: title)}

  def handle_event("find-chats", %{"query" => query}, socket) do
    found? = &String.contains?(String.downcase(&1), String.downcase(String.trim(query)))

    {:noreply,
     assign(socket,
       query: query,
       chats:
         Enum.filter(@chats, fn chat ->
           Enum.any?([chat | chat[:workers] || []], &found?.(&1.title))
         end),
       questions: Enum.filter(@questions, fn {_, title} -> found?.(title) end)
     )}
  end
end
