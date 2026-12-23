defmodule LanternDemoWeb.ChatLiveTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint LanternDemoWeb.Endpoint

  @best_day "Which day sold best last week?"
  @reorder "What should I reorder today?"
  @refund "Can you refund order 2318?"

  defp open do
    {:ok, view, _html} = live(build_conn(), "/agent/chat")
    view
  end

  defp ask(view, question),
    do: view |> element(".lui-agent-answer-next button", question) |> render_click()

  defp decide(view, params), do: view |> element(".lui-agent-ask") |> render_submit(params)

  defp until(view, selector, text \\ nil, tries \\ 300) do
    cond do
      has_element?(view, selector, text) -> view
      tries == 0 -> flunk("no #{selector} #{text} in\n" <> render(view))
      true -> Process.sleep(10) && until(view, selector, text, tries - 1)
    end
  end

  # Send is back, and the last answer offers what to ask next.
  defp done(view),
    do: view |> until("#prompt-send") |> until("#messages > :last-child .lui-agent-answer-next")

  test "it starts by saying that it is scripted, with three questions" do
    view = open()
    assert has_element?(view, "#messages", "A script plays the model")

    for question <- [@best_day, @reorder, @refund],
        do: assert(has_element?(view, ".lui-agent-answer-next button", question))
  end

  test "the best day: steps, a tool, a chart, the answer and its source" do
    view = open()
    ask(view, @best_day)
    assert has_element?(view, "#prompt-stop")
    assert has_element?(view, "[role=log][aria-busy=true]")
    done(view)

    assert has_element?(view, "[role=log][aria-busy=false]")
    assert has_element?(view, ".lui-agent-thinking[data-state=done]", "Compares the days")
    assert has_element?(view, ".lui-agent-tool-output", "$1,284")
    assert has_element?(view, ".lui-agent-insight-axis", "Sat")
    assert has_element?(view, ".lui-agent-answer strong", "Saturday")
    assert has_element?(view, ".lui-agent-answer-list", "Till report")
    # The questions of the first message are gone, and this one is not offered again.
    assert view
           |> render()
           |> LazyHTML.from_fragment()
           |> LazyHTML.query(".lui-agent-answer-next")
           |> Enum.count() == 1

    refute has_element?(view, ".lui-agent-answer-next button", @best_day)
  end

  test "what to reorder: a table, and then a second question" do
    view = open()
    ask(view, @reorder)
    done(view)
    assert has_element?(view, ".lui-agent-answer table td", "3 days")

    ask(view, @best_day)
    view |> until(".lui-agent-insight") |> done()
    assert has_element?(view, ".lui-agent-answer table td", "3 days")
  end

  test "the refund waits, and a yes, another amount and a no lead somewhere" do
    for {answer, note, result} <- [
          {%{"answer" => "all"}, "$38.00 approved", "$38.00"},
          {%{"answer_other" => "$20"}, "$20.00 approved", "the other $18.00"},
          {%{"answer" => "nothing"}, "Nothing refunded", "Nothing was refunded"}
        ] do
      view = open()
      ask(view, @refund)
      until(view, ".lui-agent-ask")
      assert has_element?(view, "[role=log][aria-busy=false]")
      assert has_element?(view, "#prompt-stop")

      decide(view, answer)
      assert has_element?(view, ".lui-agent-ask .lui-agent-done", note)
      refute has_element?(view, ".lui-agent-ask button")
      done(view)
      assert has_element?(view, "#messages > :last-child .lui-agent-answer", result)

      assert has_element?(view, ".lui-agent-tools", "back to the card") ==
               (note != "Nothing refunded")
    end
  end

  test "an amount that cannot be is refused" do
    view = open()
    ask(view, @refund)
    until(view, ".lui-agent-ask")

    for amount <- ["", "39", "0", "-5", "20 euros", "1e400"] do
      decide(view, %{"answer_other" => amount})
      assert has_element?(view, ".lui-agent-ask [role=alert]", "Write an amount"), amount
    end

    decide(view, %{})
    decide(view, %{"answer_other" => "38"})
    refute has_element?(view, ".lui-agent-ask [role=alert]")
    done(view)
  end

  test "stop ends the task, at work and while it waits, and it can go on" do
    view = open()
    ask(view, @best_day)
    view |> element("#prompt-stop") |> render_click()
    assert has_element?(view, "#prompt-send")
    assert has_element?(view, "#messages > :last-child", "Stopped.")
    before = render(view)
    Process.sleep(250)
    assert render(view) == before

    view
    |> element("#prompt")
    |> render_submit(%{"text" => "can you refund ORDER 2318", "message_id" => "1"})

    until(view, ".lui-agent-ask")
    view |> element("#prompt-stop") |> render_click()
    refute has_element?(view, ".lui-agent-ask")
    # Clicks that come too late.
    render_click(view, "stop")
    render_click(view, "decide", %{"answer" => "all"})
    refute has_element?(view, "#messages", "back to the card")

    view |> element("#prompt") |> render_submit(%{"text" => @best_day, "message_id" => "2"})
    render_click(view, "ask", %{"text" => @reorder})
    done(view)
    refute has_element?(view, "table")
  end

  test "text it does not know gets an honest answer, and stays text" do
    view = open()
    view |> element("#prompt") |> render_submit(%{"text" => "<b>Rain?</b>", "message_id" => "1"})
    done(view)
    assert has_element?(view, "[data-align=end]", "<b>Rain?</b>")
    assert has_element?(view, "#messages > :last-child", "I have no answer to that.")

    for question <- [@best_day, @reorder, @refund],
        do: assert(has_element?(view, ".lui-agent-answer-next button", question))
  end

  test "start again clears it, also in the middle of an answer" do
    view = open()
    ask(view, @best_day)
    until(view, ".lui-agent-thinking")
    view |> element("[aria-label='Start again']") |> render_click()
    assert has_element?(view, "#messages > :only-child", "A script plays the model")
    Process.sleep(150)
    assert has_element?(view, "#messages > :only-child", "A script plays the model")
    ask(view, @reorder)
    done(view)
  end

  # The test client always says that it is the first mount.
  test "after a lost connection it says so and offers the questions" do
    private = %{
      connect_params: %{"_mounts" => 1},
      lifecycle: %Phoenix.LiveView.Lifecycle{},
      live_temp: %{}
    }

    socket = %Phoenix.LiveView.Socket{transport_pid: self(), private: private}
    {:ok, socket} = LanternDemoWeb.ChatLive.mount(%{}, %{}, socket)
    assert socket.assigns.answer.text =~ "The connection was lost"
    assert socket.assigns.answer.follow_ups == [@best_day, @reorder, @refund]
  end

  test "the task ends with the page" do
    # The test is linked to the page it ends.
    Process.flag(:trap_exit, true)
    view = open()
    ask(view, @refund)
    {:links, links} = Process.info(view.pid, :links)

    [task] =
      for pid <- links,
          is_pid(pid),
          {:dictionary, words} <- [Process.info(pid, :dictionary)],
          view.pid in Keyword.get(words, :"$callers", []),
          do: Process.monitor(pid)

    GenServer.stop(view.pid, :shutdown)
    assert_receive {:DOWN, ^task, :process, _pid, _reason}, 500
  end
end
