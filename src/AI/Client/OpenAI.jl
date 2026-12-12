# OpenAI Chat Completions 兼容适配器(覆盖 DeepSeek/Kimi/GLM/Qwen/Ollama/LM Studio 等)

function openai_body(p::AIProvider, messages::Vector{ChatMessage}; tools)
    ms = Any[]
    liveids = Set{String}()   #前一条 assistant 声明的 tool_call id:孤儿 tool 消息(```tool
    for m in messages         #文本回退会产生)必须降级为 user,否则严格校验的供应商直接 400
        if m.role == "tool"
            if String(m.toolcallid) in liveids
                push!(ms, Dict("role" => "tool", "content" => m.content, "tool_call_id" => m.toolcallid))
            else
                push!(ms, Dict("role" => "user", "content" => string("[tool result (", m.toolcallid, ")]\n", m.content)))
            end
        elseif !isempty(m.toolcalls)
            empty!(liveids)
            foreach(tc -> push!(liveids, String(get(tc, "id", ""))), m.toolcalls)
            push!(
                ms,
                Dict(
                    "role" => "assistant",
                    "content" => (isempty(m.content) ? nothing : m.content),
                    "tool_calls" => Any[
                        Dict(
                            "id" => tc["id"],
                            "type" => "function",
                            "function" => Dict("name" => tc["name"], "arguments" => tc["arguments"])
                        ) for tc in m.toolcalls
                    ]
                )
            )
        else
            m.role == "user" && empty!(liveids)   #新 user 轮之后不应再有 tool 结果
            if m.role == "user" && !isempty(m.images)
                #vision 输入:content 变 parts 数组(text + image_url data-URI)
                parts = Any[Dict("type" => "text", "text" => m.content)]
                for (mime, b64, _) in m.images
                    push!(parts, Dict("type" => "image_url", "image_url" => Dict("url" => "data:$mime;base64,$b64")))
                end
                push!(ms, Dict("role" => m.role, "content" => parts))
            else
                push!(ms, Dict("role" => m.role, "content" => m.content))
            end
        end
    end
    body = Dict{String,Any}(
        "model" => p.model,
        "messages" => ms,
        "temperature" => p.temperature,
        "stream" => p.stream
    )
    #思考挡位:openai 系协议(OpenAI o/gpt-5、StepFun step_plan 等)统一用 reasoning_effort;
    #"off" 不发送——openai 协议没有统一的关闭开关,需要关闭时用 provider.extra 填各家自有字段
    p.think in ("low", "medium", "high") && (body["reasoning_effort"] = p.think)
    mergeextra!(body, p.extra)
    tools === nothing || (body["tools"] = tools)
    return JSON.json(body)
end

function openai_delta!(obj, content, reasoning, tcs, on_delta)
    haskey(obj, "error") && error(get(obj["error"], "message", "unknown provider error"))
    chs = get(obj, "choices", nothing)
    (chs isa Vector && !isempty(chs)) || return nothing
    ch = chs[1]
    delta = get(ch, "delta", nothing)
    if delta !== nothing
        c = get(delta, "content", nothing)
        c isa AbstractString && !isempty(c) && (push!(content, c); on_delta(:text, c))
        r = get(delta, "reasoning_content", nothing)
        r isa AbstractString && !isempty(r) && (push!(reasoning, r); on_delta(:reasoning, r))
        for tcd in get(delta, "tool_calls", Any[])
            idx = tcd["index"]
            tc = get!(tcs, idx) do
                Dict{String,Any}("id" => "", "name" => "", "args" => String[])
            end
            id = get(tcd, "id", "")
            isempty(id) || (tc["id"] = id)
            fn = get(tcd, "function", nothing)
            if fn !== nothing
                n = get(fn, "name", "")
                (n isa AbstractString && !isempty(n) && tc["name"] == "") && (tc["name"] = n)
                a = get(fn, "arguments", "")
                a isa AbstractString && !isempty(a) && push!(tc["args"], a)
            end
        end
    end
    return get(ch, "finish_reason", nothing)
end

function openai_chat!(
    on_delta::Function,
    p::AIProvider,
    messages::Vector{ChatMessage};
    tools=nothing,
    stop=() -> false,
    timeout=aiconf().timeout
)
    url = rstrip(p.baseurl, '/') * "/chat/completions"
    headers = ["Authorization" => "Bearer $(resolvekey(p))", "Content-Type" => "application/json"]
    body = openai_body(p, messages; tools)
    content, reasoning = String[], String[]
    tcs = Dict{Int,Dict{String,Any}}()
    status = Ref(:done)
    if p.stream
        sse_request(url, headers, body, timeout, stop, status) do payload
            payload == "[DONE]" && return
            try
                openai_delta!(JSON.parse(payload), content, reasoning, tcs, on_delta)
            catch e
                e isa ErrorException && rethrow()   # provider error 帧必须上抛
                # 其余单帧解析失败(罕见分帧切割)不致命,跳过
            end
        end
    else
        resp = HTTP.request("POST", url, headers, body; read_idle_timeout=max(1, round(Int, timeout)), connect_timeout=15, retry=false)
        obj = JSON.parse(String(resp.body))
        haskey(obj, "error") && error(get(obj["error"], "message", "unknown provider error"))
        ch = get(get(obj, "choices", [Dict()]), 1, Dict())
        msg = get(ch, "message", Dict())
        c = get(msg, "content", nothing)
        c isa AbstractString && !isempty(c) && (push!(content, c); on_delta(:text, c))
        for tc in get(msg, "tool_calls", Any[])
            fn = get(tc, "function", Dict())
            tcs[length(tcs) + 1] = Dict(
                "id" => get(tc, "id", ""),
                "name" => get(fn, "name", ""),
                "args" => String[get(fn, "arguments", "")]
            )
        end
    end
    return ChatResult(status[], join(content), join(reasoning), normtoolcalls(tcs))
end
