# 纯 LLM 客户端协议层:只依赖 HTTP/JSON 与 Config.jl 的 AIProvider,
# 对 QInsControl 其余部分零依赖——可整体抽出独立测试/独立打包。

"""
    ChatMessage(role, content=""; toolcalls=Any[], toolcallid="", reasoning="", images=())

与协议无关的对话消息。`toolcalls` 仅 assistant 消息携带,元素为
`Dict("id"=>..., "name"=>..., "arguments"=>JSON字符串)`,两种协议适配器统一成该格式;
`toolcallid` 仅 role=="tool" 时使用;`reasoning` 是推理模型思维链(仅供展示,不回传);
`images` 仅 user 消息携带,元素为 (mime, base64, name) 三元组——vision 模型的图片输入,
空 = 纯文本消息(两种适配器此时行为与从前完全一致)。
"""
mutable struct ChatMessage
    role::String
    content::String
    toolcalls::Vector{Any}
    toolcallid::String
    reasoning::String
    images::Vector{NTuple{3,String}}
end
ChatMessage(role::AbstractString, content::AbstractString="";
    toolcalls=Any[], toolcallid="", reasoning="", images=NTuple{3,String}[]) =
    ChatMessage(String(role), String(content), Any[tc for tc in toolcalls], String(toolcallid),
        String(reasoning), NTuple{3,String}[im for im in images])

"chat! 的返回:status ∈ :done | :aborted | :error"
struct ChatResult
    status::Symbol
    content::String
    reasoning::String
    toolcalls::Vector{Any}
end

"""
    chat!(on_delta, provider, messages; tools=nothing, stop=()->false, timeout=aiconf().timeout)

按 provider.apitype 分派到 openai/anthropic 适配器。`on_delta(kind, text)` 接收
`(:text|"reasoning", 增量)` 流式回调;`stop()` 在 SSE 帧之间轮询,返回 true 即中止。
`tools` 使用 OpenAI function-calling 格式(anthropic 适配器内部自行转换)。
外层带连接层瞬断自愈:请求尚未吐出任何增量时,EOF/连接重置/解压流错序自动换新连接重试一次
(已吐过增量则原样抛出——流中重试会造成文本重复)。
"""
function chat!(
    on_delta::Function,
    p::AIProvider,
    messages::Vector{ChatMessage};
    tools=nothing,
    stop=() -> false,
    timeout=aiconf().timeout
)
    streamed = Ref(false)
    wrapped = function (kind, s)
        streamed[] = true
        on_delta(kind, s)
    end
    try
        return String(p.apitype) == "anthropic" ?
               anthropic_chat!(wrapped, p, messages; tools, stop, timeout) :
               openai_chat!(wrapped, p, messages; tools, stop, timeout)
    catch e
        streamed[] && rethrow()
        istransientconn(e) || rethrow()
        @warn "[AI] connection dropped before any content arrived; retrying once on a fresh connection" exception = e
        return String(p.apitype) == "anthropic" ?
               anthropic_chat!(wrapped, p, messages; tools, stop, timeout) :
               openai_chat!(wrapped, p, messages; tools, stop, timeout)
    end
end

"连接层瞬断识别:TranscodingStreams 的 close→read 错序、EOF、IOError(连接重置)。
这类错误的原始信息对用户没有诊断价值,且换一条新连接即可恢复。"
function istransientconn(e)
    e isa EOFError && return true
    e isa Base.IOError && return true
    #isrecoverable 是 HTTP.jl 的官方瞬态判定(连接被重置/提前关闭/连接或握手超时等 HTTPError);
    #HTTP.isrecoverable 自 2.x 起导出(1.x 只藏在内部子模块里),用 isdefined 守卫
    isdefined(HTTP, :isrecoverable) && e isa Exception && HTTP.isrecoverable(e) && return true
    if e isa ArgumentError
        msg = sprint(showerror, e)
        occursin("change the mode from close", msg) && return true
        (occursin("stream", lowercase(msg)) && occursin("closed", lowercase(msg))) && return true
    end
    return false
end

# —— 工具 schema(OpenAI 格式为准,anthropic 适配器转换) ——
function toolsschemas(tools::Vector)
    return Any[
        Dict(
            "type" => "function",
            "function" => Dict(
                "name" => t.name,
                "description" => t.description,
                "parameters" => Dict(
                    "type" => "object",
                    "properties" => Dict(p[1] => Dict("type" => p[2], "description" => p[3]) for p in t.props),
                    "required" => collect(String, t.required)
                )
            )
        ) for t in tools
    ]
end

# —— 共用小工具 ——
normtoolcalls(tcs::Dict{Int,Dict{String,Any}}) = Any[
    Dict(
        "id" => tc["id"] == "" ? "call_$i" : tc["id"],
        "name" => tc["name"],
        "arguments" => join(tc["args"])
    ) for (i, (_, tc)) in enumerate(sort(collect(tcs); by=first))
]

"把 provider.extra 的 JSON 对象合并进请求 body 顶层(用户键覆盖默认);非法 JSON 告警后忽略。
用于各供应商自有参数(GLM thinking / Qwen enable_thinking 等)的兜底。"
function mergeextra!(body::Dict{String,Any}, extra::AbstractString)
    isempty(strip(extra)) && return body
    obj = try
        JSON.parse(String(extra))
    catch
        @warn "[AI] provider extra body is not valid JSON - ignored" extra = first(String(extra), 120)
        return body
    end
    obj isa AbstractDict || (@warn "[AI] provider extra body must be a JSON object - ignored"; return body)
    for (k, v) in obj
        body[String(k)] = v
    end
    return body
end

"从供应商错误里提取可读信息:StatusError 带完整 response body(通常是 JSON 的 error.message),
裸 showerror 只有状态码,用户无法区分欠费/模型名错/上下文超限;报错文本不得包含请求头(密钥)"
function friendlyaierror(e)
    e isa HTTP.StatusError || return sprint(showerror, e)
    base = "provider returned HTTP $(e.status)"
    raw = try
        String(e.response.body)
    catch
        ""
    end
    isempty(strip(raw)) && return base
    msg = try
        obj = JSON.parse(raw)
        obj isa AbstractDict || return ""
        err = get(obj, "error", nothing)
        err isa AbstractDict ? string(get(err, "message", "")) :
        string(get(obj, "message", get(obj, "detail", "")))
    catch
        ""
    end
    isempty(strip(msg)) || return string(base, ": ", first(strip(msg), 400))
    return string(base, ": ", first(strip(raw), 300))
end

function sse_request(f::Function, url, headers, body, timeout, stop, status)
    #HTTP 1.x 形态:response_stream 让 HTTP 自己处理 chunked/CL 解码与响应边界,
    #我们只逐行读 BufferStream——1.x 直接 eachline(Stream) 是裸 socket 读,不感知
    #响应结束,读完会撞 EOF 抛 RequestError(实测)。
    #HTTP 2.x 沿用同一形态(resp.body 为 nothing,数据只写入 response_stream);超时用
    #read_idle_timeout(两次读之间的最长等待),即 1.x readtimeout 在 2.x 的对应关键字。
    #SSE 的 data: 事件多行 data 合并语义与流式协议一致。
    #请求放在子任务里跑:阻塞读期间无法轮询 stop(思考型模型长时间不出首帧);
    #停止时关 buf 掐断读写两端,流式中止立刻生效。
    #不能用 schedule(InterruptException) 强断:轮询判定与任务结束存在竞态,若任务恰已进入
    #收尾钩子(task_done_hook),异常会投递进无人处理的位置,Julia 以 "no exception handler"
    #直接强退整个进程(实测:停止时机撞上流自然结束即触发)
    err = Ref{Any}(nothing)
    buf = Base.BufferStream()
    t = errormonitor(Threads.@spawn begin
        try
            HTTP.request("POST", url, headers, body;
                response_stream = buf,
                read_idle_timeout = max(1, round(Int, timeout)), connect_timeout = 15,
                retry = false, status_exception = true)
        catch e
            #保留先到的错误:读侧(f 回调)可能已记录更早的根因
            status[] == :aborted || (err[] = err[] === nothing ? e : err[])
        finally
            close(buf) #读端据此收到干净的 EOF
        end
    end)
    #停止监视:读循环只在数据到达时才轮询 stop(思考型模型长时间不出帧时根本轮不到);
    #独立任务周期检查,命中即置 aborted 并关 buf,读循环与 request 任务同时被掐断
    Threads.@spawn begin
        try
            while !istaskdone(t) && !stop()
                sleep(0.1)
            end
            istaskdone(t) || (status[] = :aborted; close(buf))
        catch
        end
    end
    dataline = ""
    try
        for line in eachline(buf)
            stop() && (status[] = :aborted; break)
            line = rstrip(line, '\r')
            if startswith(line, "data:")
                dataline *= line[6:end]
            elseif line == "" && dataline != ""
                payload = String(strip(dataline))
                dataline = ""
                f(payload)
            end
        end
        dataline == "" || f(String(strip(dataline)))
    catch e
        #读侧异常(如停止时管道写端报错):仅在无任务侧错误时记它,aborted 交给上层判定
        status[] == :aborted || (err[] = err[] === nothing ? e : err[])
    end
    #中止/出错后流对本函数已无意义:关 buf 掐断 request 任务的写入(它可能还在收服务器
    #剩余内容,不关则 wait(t) 要等整段流结束——长回复停止实测 9s),随即返回不等任务收尾
    #(任务可能阻塞在 socket 读上,close(buf) 叫不醒;等它只会让"已停止"的会话继续占忙碌。
    #任务经 errormonitor 兜底,收尾异常被自身 catch 吞掉)
    if status[] == :aborted || err[] !== nothing
        try; close(buf); catch; end
        err[] === nothing || throw(err[])
        return nothing
    end
    wait(t)
    err[] === nothing || throw(err[]) #不能用 rethrow:此处不在 catch 作用域,1.12 会抛 "rethrow not allowed" 掩盖真错误
    return nothing
end

include("OpenAI.jl")
include("Anthropic.jl")
