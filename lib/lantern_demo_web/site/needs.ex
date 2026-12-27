defmodule LanternDemoWeb.Site.Needs do
  @moduledoc """
  The Elixir that a sample needs in the LiveView of the person who copies it: the assigns, the
  events and the functions behind them. It is cut from the examples module that runs on the page,
  so the two cannot differ. `nil` when the template is enough.
  """

  @event ~r/(?:phx-[a-z-]+|on_\w+|row_toggle|event)=(?:"([^"]+)"|\{((?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*)\})|"phx-[a-z-]+": "([^"]+)"/
  # What a component sends without an attribute that names it.
  @sent %{data_table: ~w(toggle_select select_all_page select_all_matching clear_selection)}
  @given ~w(flash uploads streams myself inner_block)a

  @doc "The code for the sample `name` of `examples`, and what its template asks for."
  def of(examples, name) do
    module = parse(examples.source())
    template = Enum.find(examples.examples(), &(&1.name == name)).source

    asked = %{
      assigns: MapSet.new(assigns(template)),
      events: MapSet.new(events(template)),
      calls: MapSet.new(calls(template, module))
    }

    # An event that the component sends by itself, such as `toggle_select` of a table, counts
    # when its handler is about an assign of this template.
    own =
      for h <- module.handlers,
          event <- events_of(h),
          event in defaults(template),
          touches?(h, asked),
          do: event

    asked = Map.update!(asked, :events, &into(&1, own))
    code = grow(module, asked, examples)
    code = if agent?(template), do: agent() <> code, else: code

    if code != "",
      do: %{code: code, assigns: Enum.sort(asked.assigns), events: Enum.sort(asked.events)}
  end

  # A handler can read an assign, and a function can call another one: go on until nothing is new.
  defp grow(module, asked, examples) do
    handlers =
      Enum.filter(module.handlers, fn h -> Enum.any?(events_of(h), &(&1 in asked.events)) end)

    # A sample that plays starts where its script ends.
    final =
      for name <- examples.scripts(),
          name in asked.assigns,
          do: {name, final(examples.script(name))}

    mount =
      module.init
      |> cut(MapSet.difference(asked.assigns, MapSet.new(Keyword.keys(final))), module)
      |> played(final)

    params = cut(module.params, asked.assigns, module)
    functions = Enum.filter(module.functions, &({&1.name, &1.arity} in asked.calls))
    parts = Enum.map(handlers, & &1.ast) ++ [mount, params] ++ Enum.map(functions, & &1.ast)
    text = Enum.map_join(functions, "\n", &heex(&1.ast))

    grown = %{
      assigns: into(asked.assigns, Enum.flat_map(parts, &reads/1)),
      events: into(asked.events, Enum.flat_map(parts, &sent/1) ++ events(text)),
      calls:
        into(asked.calls, Enum.flat_map(parts, &local_calls(&1, module)) ++ calls(text, module))
    }

    if grown == asked,
      do: write(module, asked, handlers, mount, params, functions),
      else: grow(module, grown, examples)
  end

  defp used_components(template) do
    for [_, name] <- Regex.scan(~r/<\.([a-z]\w*)/, template), uniq: true, do: String.to_atom(name)
  end

  defp agent?(template) do
    own =
      for {_, module} <- LanternUI.Agent.__components__(),
          {name, _} <- module.__components__(),
          do: name

    Enum.any?(used_components(template), &(&1 in own))
  end

  defp agent do
    """
    # Below `use LanternUI`. Its script and CSS are on the page "Agent", under "Install".
    use LanternUI.Agent

    """
  end

  defp defaults(template),
    do: Enum.flat_map(used_components(template), &Map.get(@sent, &1, []))

  defp touches?(handler, asked) do
    case reads(handler.ast) ++ written(handler.ast) do
      [] -> false
      names -> Enum.all?(names, &(&1 in asked.assigns))
    end
  end

  defp into(set, list), do: MapSet.union(set, MapSet.new(list))

  # The sections of the module

  defp parse(source) do
    {:defmodule, _, [_, [{_, body}]]} =
      Code.string_to_quoted!(source,
        literal_encoder: &{:ok, {:__block__, &2, [&1]}},
        unescape: false,
        token_metadata: true
      )

    empty = %{init: nil, params: nil, handlers: [], functions: [], attributes: []}

    body
    |> statements()
    |> Enum.reduce(empty, fn
      {:@, _, [{name, _, [_]}]} = ast, acc
      when name not in [:moduledoc, :doc, :keyboard, :accessibility] ->
        Map.update!(acc, :attributes, &(&1 ++ [%{name: name, ast: ast}]))

      {kind, _, [head | _]} = ast, acc when kind in [:def, :defp] ->
        case head_name(head) do
          :init ->
            %{acc | init: ast}

          :params ->
            %{acc | params: ast}

          :handle_event ->
            Map.update!(acc, :handlers, &(&1 ++ [%{head: head, ast: simple(ast)}]))

          name ->
            Map.update!(
              acc,
              :functions,
              &(&1 ++ [%{name: name, arity: arity(head), ast: simple(ast)}])
            )
        end

      _other, acc ->
        acc
    end)
  end

  defp statements({:__block__, _, list}), do: list
  defp statements(one), do: [one]

  defp head_name({:when, _, [head | _]}), do: head_name(head)
  defp head_name({name, _, _}), do: name

  defp arity({:when, _, [head | _]}), do: arity(head)
  defp arity({_, _, args}), do: length(args || [])

  defp literal({:__block__, _, [value]}), do: value
  defp literal(value) when is_atom(value) or is_binary(value), do: value
  defp literal(_), do: nil

  # What a piece of code uses

  defp assigns(text) do
    for [_, name] <- Regex.scan(~r/(?<![\w.@])@(?:streams\.|uploads\.)?([a-z]\w*[?!]?)/, text),
        name = String.to_atom(name),
        name not in @given,
        do: name
  end

  defp events(text) do
    Enum.flat_map(Regex.scan(@event, text), fn
      [_, "", "", event] ->
        [event]

      [_, event] ->
        [event]

      [_, "", code] ->
        pushed = for [_, event] <- Regex.scan(~r/push\(\s*"([^"]+)"/, code), do: event
        plain = for [_, event] <- Regex.scan(~r/(?:^|do:|else:|&&)\s*"([^"]+)"/, code), do: event
        pushed ++ plain
    end)
  end

  defp calls(text, module) do
    for %{name: name, arity: arity} <- module.functions,
        text =~ ~r/(?<![\w.:])#{Regex.escape(to_string(name))}\(|<\.#{name}\b|&#{name}\//,
        do: {name, arity}
  end

  defp local_calls(ast, module) do
    calls =
      ast
      |> Macro.prewalk(&unpipe/1)
      |> found(fn
        {:&, _, [{:/, _, [{name, _, nil}, arity]}]} -> {name, literal(arity)}
        {name, _, args} when is_atom(name) and is_list(args) -> {name, length(args)}
      end)

    for %{name: name, arity: arity} <- module.functions, {name, arity} in calls, do: {name, arity}
  end

  defp events_of(%{head: {:when, _, [_, guard]}}), do: words(guard)
  defp events_of(%{head: {_, _, [event | _]}}), do: List.wrap(literal(event))

  defp words(ast) do
    found(ast, fn {:<<>>, _, [words]} when is_binary(words) -> words end)
    |> Enum.flat_map(&String.split/1)
  end

  defp reads(ast) do
    found(ast, fn
      {{:., _, [{{:., _, [_, :assigns]}, _, []}, name]}, _, []} ->
        name

      {{:., _, [Access, :get]}, _, [{{:., _, [_, :assigns]}, _, []}, name]} ->
        literal(name)

      {update, _, [_, name | _]} when update in [:update, :stream_insert] ->
        literal(name)

      {:stream_delete, _, [_, name | _]} ->
        literal(name)

      {:consume_uploaded_entries, _, [_, name | _]} ->
        literal(name)

      {:|>, _, [_, {update, _, [name | _]}]} when update in [:update, :stream_insert] ->
        literal(name)

      {:play, _, [_, name | _]} ->
        literal(name)

      {:=, _, [{:%{}, _, pairs}, {{:., _, [_, :assigns]}, _, []}]} ->
        Enum.map(pairs, &literal(elem(&1, 0)))

      {:|>, _, [_, {:play, _, [name | _]}]} ->
        literal(name)
    end)
    |> List.flatten()
    |> Enum.filter(&is_atom/1)
  end

  # `send(self(), "loaded")`: a message with the name of an event.
  defp sent(ast) do
    found(ast, fn
      {send, _, [_, message | _]} when send in [:send, :send_after] -> literal(message)
      {{:., _, [_, :send_after]}, _, [_, message | _]} -> literal(message)
    end)
    |> Enum.filter(&is_binary/1)
  end

  defp heex(ast),
    do: found(ast, fn {:sigil_H, _, [{:<<>>, _, [text]}, _]} -> text end) |> Enum.join("\n")

  # Every value that `pick` gives for a node it knows.
  defp found(ast, pick) do
    {_, found} =
      Macro.prewalk(ast, [], fn node, acc ->
        value =
          try do
            pick.(node)
          rescue
            FunctionClauseError -> nil
          end

        {node, if(value, do: [value | acc], else: acc)}
      end)

    found
  end

  # Only what this sample needs of the module's `init` and `params`

  defp cut(nil, _names, _module), do: nil

  defp cut({:def, _, [_head, [{_, body}]]} = ast, names, module) do
    kept =
      body
      |> Macro.prewalk(&unpipe/1)
      |> Macro.postwalk(&(&1 |> keep(names, module) |> pipe()))
      |> statements()
      |> used()

    if match?([{:socket, _, _}], kept), do: nil, else: put_elem(ast, 2, [hd(elem(ast, 2)), kept])
  end

  @named ~w(assign stream stream_configure allow_upload)a

  # `a |> f(b)` as `f(a, b)`, so that one rule reads both.
  defp unpipe({:|>, _, [left, {name, meta, args}]}) when is_list(args),
    do: {name, [piped: true] ++ meta, [left | args]}

  defp unpipe(ast), do: ast

  defp pipe({name, [{:piped, true} | meta], [left | args]}),
    do: {:|>, [], [left, {name, meta, args}]}

  defp pipe(ast), do: ast

  defp keep({:assign, meta, [socket, pairs]} = ast, names, _module) do
    case literal_list(pairs) do
      list when is_list(list) -> pairs(meta, socket, list, names)
      _ -> ast
    end
  end

  defp keep({{:., _, [_, name]}, _, [socket, key | _]} = ast, names, _module)
       when name in @named,
       do: if(literal(key) in names, do: ast, else: socket)

  defp keep({name, _, [socket, key | _]} = ast, names, _module) when name in @named do
    key = literal(key)
    if is_nil(key) or key in names, do: ast, else: socket
  end

  defp keep({name, _, [socket | _]} = ast, names, module) do
    own = Enum.filter(module.functions, &(&1.name == name))
    written = Enum.flat_map(own, &written(&1.ast))

    if own != [] and written != [] and Enum.all?(written, &(&1 not in names)),
      do: socket,
      else: ast
  end

  defp keep(ast, _names, _module), do: ast

  defp pairs(meta, socket, list, names) do
    case Enum.filter(list, fn {key, _} -> literal(key) in names end) do
      [] -> socket
      kept -> {:assign, Keyword.take(meta, [:piped]), [socket, kept]}
    end
  end

  # The assigns that a function of the module sets.
  defp written(ast) do
    found(ast, fn
      {:assign, _, args} when is_list(args) ->
        case args |> List.last() do
          list when is_list(list) -> Enum.map(list, fn {key, _} -> literal(key) end)
          _ -> args |> Enum.map(&literal/1) |> Enum.filter(&(is_atom(&1) and &1))
        end

      {:allow_upload, _, args} ->
        args |> Enum.map(&literal/1) |> Enum.filter(&(is_atom(&1) and &1))
    end)
    |> List.flatten()
  end

  # `x = …` stays only while something after it reads x.
  defp used(statements) do
    statements
    |> Enum.reverse()
    |> Enum.reduce([], fn
      {:=, _, [pattern, _]} = ast, rest ->
        names = variables(pattern)
        if Enum.any?(variables(rest), &(&1 in names)), do: [ast | rest], else: rest

      ast, rest ->
        [ast | rest]
    end)
  end

  defp variables(ast), do: found(ast, fn {name, _, nil} -> name end)

  defp final(frames) do
    state =
      Enum.reduce(frames, %{}, fn {_ms, change}, state -> Map.merge(state, Map.new(change)) end)

    state |> inspect(limit: :infinity, printable_limit: :infinity) |> Code.string_to_quoted!()
  end

  defp played(mount, []), do: mount
  defp played(nil, final), do: {:def, [], [nil, [quote(do: assign(socket, unquote(final)))]]}

  defp played({:def, meta, [head, body]}, final) do
    {rest, [last]} = Enum.split(body, -1)

    last =
      case last do
        {:assign, meta, [socket, list]} when is_list(list) ->
          {:assign, meta, [socket, list ++ final]}

        other ->
          quote(do: unquote(other) |> assign(unquote(final)))
      end

    {:def, meta, [head, rest ++ [last]]}
  end

  # One change at once is an `update`. The site plays it, to stop what still runs.
  defp simple(ast) do
    Macro.postwalk(ast, fn
      {:|>, meta, [socket, {:play, _, [name, frames]}]} = node ->
        simple_play(node, meta, socket, name, frames, true)

      {:play, meta, [socket, name, frames]} = node ->
        simple_play(node, meta, socket, name, frames, false)

      node ->
        node
    end)
  end

  defp simple_play(node, _meta, socket, name, frames, piped?) do
    with list when is_list(list) <- literal_list(frames),
         [first | rest] <- Enum.map(list, &frame/1),
         {0, change} when is_list(change) <- first,
         true <- Enum.all?(rest, &match?({_, []}, &1)) do
      change = {:%{}, [], change}
      merge = quote(do: &Map.merge(&1, unquote(change)))

      if piped?,
        do: quote(do: unquote(socket) |> update(unquote(name), unquote(merge))),
        else: quote(do: update(unquote(socket), unquote(name), unquote(merge)))
    else
      _ -> node
    end
  end

  defp literal_list({:__block__, _, [list]}) when is_list(list), do: list
  defp literal_list(other), do: other

  defp frame({:__block__, _, [{ms, change}]}), do: {number(ms), literal_list(change)}
  defp frame({ms, change}), do: {number(ms), literal_list(change)}
  defp frame(_), do: nil

  defp number({:__block__, meta, _}),
    do: meta[:token] |> to_string() |> String.replace("_", "") |> String.to_integer()

  defp number(_), do: nil

  # Writing it down

  defp write(module, asked, handlers, mount, params, functions) do
    handled = Enum.flat_map(handlers, &events_of/1)
    ignored = Enum.sort(asked.events) -- handled
    parts = Enum.map(handlers, & &1.ast) ++ [mount, params] ++ Enum.map(functions, & &1.ast)
    play? = Enum.any?(parts, &(found(&1, fn {:play, _, _} -> true end) != []))
    sent? = Enum.any?(parts, &(sent(&1) != []))

    [
      attributes(module, parts),
      mount && callback("mount(_params, _session, socket)", :ok, mount),
      params && callback(params_head(params), :noreply, params),
      Enum.map(handlers, & &1.ast),
      ignored != [] && ignore(ignored),
      sent? &&
        "def handle_info(event, socket) when is_binary(event), do: handle_event(event, %{}, socket)",
      play? && play(),
      Enum.map(functions, & &1.ast)
    ]
    |> List.flatten()
    |> Enum.filter(& &1)
    |> Enum.map_join("\n\n", &text/1)
  end

  defp attributes(module, parts) do
    names =
      Stream.iterate({[], parts}, fn {names, parts} ->
        new =
          for {:@, _, [{name, _, nil}]} <- Enum.flat_map(parts, &attribute_reads/1),
              name not in names,
              uniq: true,
              do: name

        {names ++ new, for(%{name: name, ast: ast} <- module.attributes, name in new, do: ast)}
      end)
      |> Enum.find(fn {_, parts} -> parts == [] end)
      |> elem(0)

    for %{name: name, ast: ast} <- module.attributes, name in names, do: ast
  end

  defp attribute_reads(ast), do: found(ast, fn {:@, _, [{_, _, nil}]} = read -> read end)

  defp params_head({:def, _, [{_, _, [params | _]} | _]}),
    do: "handle_params(#{text(params)}, _uri, socket)"

  defp callback(head, ok, {:def, _, [_, body]}) do
    {rest, [last]} = Enum.split(body, -1)
    head = Code.string_to_quoted!(head)
    body = {:__block__, [], rest ++ [{ok, last}]}
    if rest == [], do: {:def, [], [head, [do: {ok, last}]]}, else: {:def, [], [head, [do: body]]}
  end

  defp ignore([event]),
    do: ~s|def handle_event("#{event}", _params, socket), do: {:noreply, socket}|

  defp ignore(events),
    do:
      "def handle_event(event, _params, socket) when event in ~w(#{Enum.join(events, " ")}), do: {:noreply, socket}"

  defp play do
    ~S'''
    # Changes an assign step by step, each after some milliseconds, as an answer that comes in.
    defp play(socket, name, [{0, change} | rest]),
      do: socket |> update(name, &Map.merge(&1 || %{}, Map.new(change))) |> play(name, rest)

    defp play(socket, name, [{ms, change} | rest]) do
      Process.send_after(self(), {:play, name, [{0, change} | rest]}, ms)
      socket
    end

    defp play(socket, _name, []), do: socket

    def handle_info({:play, name, frames}, socket), do: {:noreply, play(socket, name, frames)}
    '''
  end

  defp text(code) when is_binary(code),
    do:
      code
      |> Code.format_string!(locals_without_parens: [])
      |> IO.iodata_to_binary()
      |> String.trim()

  defp text(ast),
    do:
      ast
      |> Code.quoted_to_algebra(escape: false)
      |> Inspect.Algebra.format(98)
      |> IO.iodata_to_binary()
      |> text()
end
