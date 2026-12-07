
export remote_startcpu!, remote_stopcpu!, remote_cpumode!, remote_find_resources!, remote_connect!, remote_logout!
export remote_setbusy!, remote_unsetbusy!, remote_getcpuinfo
export remote_write, remote_query, remote_read, remote_qtread, remote_qtset, remote_qtsweep, remote_idn_get
export remote_write_ex, remote_query_ex, remote_read_ex, remote_qtread_ex, remote_qtset_ex
export remote_call_driver, remote_driver_probe
export remote_setport!, remote_setmaxclients!, remote_setbuflen!, remote_startserver!, remote_stopserver!
export remote_servermode!, remote_deleteclient!, remote_servernewmsg!, remote_fetchserver
export remote_startrefresh, remote_stoprefresh, putinput!, takeoutput!, isoutputready
export remote_continue, remote_check_instr, remote_def_prog, remote_runtask
export isready_databufrc, isready_extradatabufrc, isready_progressrc, take_databufrc!, take_extradatabufrc!, take_progressrc!
export syncattr, getattr, attrtodict
export startlogger, stoplogger


const LOGIO = IOBuffer()
const LOGGER = Ref{SimpleLogger}() #update_log 持其内部锁做 take!,防与并发日志写撕裂 IOBuffer
const LOGGERTASK = Ref{Task}()

const CPU = Processor()
const QICSERVER = QICServer()

const SWEEPCTS = Dict{String,Dict{String,Dict{String,Tuple{Ref{Bool},Controller}}}}()
const SWEEPCTSLOCK = ReentrantLock() #SWEEPCTS 的增删改查互斥:DAQ 任务线程会经 FeedbackBlock 生成代码并发迭代它(Ref 标志本身无需持锁)
const REFRESHCTS = Dict{String,Dict{String,Controller}}()
const REFRESHTASK = Ref{Task}()
global REFRESHINRC::RemoteChannel{Channel{Tuple{String,String,String,Cfloat}}}
global REFRESHOUTRC::RemoteChannel{Channel{Tuple{String,String,String,String}}}

const BLOCK = Threads.Condition()
global DATABUFRC::RemoteChannel{Channel{Vector{NTuple{2,String}}}}
global EXTRADATABUFRC::RemoteChannel{Channel{Tuple{String,Vector{Any}}}}
global PROGRESSRC::RemoteChannel{Channel{Vector{Tuple{UUID,Int,Int,Float64}}}}

###### Logger ######
function startlogger(dir)
    DEBUG && return
    SYNCSTATES[IsLogging] = true
    LOGGER[] = SimpleLogger(LOGIO)
    global_logger(LOGGER[])
    LOGGERTASK[] = errormonitor(
        Threads.@spawn while SYNCSTATES[IsLogging]
            #捕获收进循环体:单次写盘失败不该永久终结日志任务
            @trycatch mlstr("error in local logging task") update_log(dir, SYNCSTATES)
            sleep(1)
        end
    )
    sleep(0.1)
    if istaskstarted(LOGGERTASK[])
        @info mlstr("local logging task started")
    else
        @warn mlstr("local logging task not started")
    end
    nprocs() > 1 && remotecall_wait(workers()[1], SYNCSTATES, dir) do SYNCSTATES, dir
        LOGGER[] = SimpleLogger(LOGIO)
        global_logger(LOGGER[])
        LOGGERTASK[] = errormonitor(
            Threads.@spawn while SYNCSTATES[IsLogging]
                @trycatch mlstr("error in remote logging task") update_log(dir, SYNCSTATES)
                sleep(1)
            end
        )
        sleep(0.1)
        if istaskstarted(LOGGERTASK[])
            @info mlstr("remote logging task started")
        else
            @warn mlstr("remote logging task not started")
        end
    end
end
function stoplogger()
    DEBUG && return
    SYNCSTATES[IsLogging] = false
    @sync begin
        @async if isassigned(LOGGERTASK)
            sleep(0.1)
            istaskdone(LOGGERTASK[]) || schedule(LOGGERTASK[], mlstr("Stop local logging task"); error=true)
            if istaskdone(LOGGERTASK[])
                @info mlstr("local logging task stopped")
            else
                @warn mlstr("local logging task not stopped")
            end
        end
        nprocs() > 1 && @async remotecall_wait(workers()[1]) do
            if isassigned(LOGGERTASK)
                sleep(0.1)
                istaskdone(LOGGERTASK[]) || schedule(LOGGERTASK[], mlstr("Stop remote logging task"); error=true)
                if istaskdone(LOGGERTASK[])
                    @info mlstr("remote logging task stopped")
                else
                    @warn mlstr("remote logging task not stopped")
                end
            end
        end
    end
end
function update_log(dir, syncstates)
    date = today()
    logdir = joinpath(dir, string(year(date)), string(year(date), "-", month(date)))
    isdir(logdir) || mkpath(logdir)
    logfile = joinpath(logdir, string(date, ".log"))
    if myid() == 1
        #持日志锁取空缓冲,与并发日志写互斥。闭包必须零参:SimpleLogger.lock 是裸
        #ReentrantLock,Base.lock(f, ::AbstractLock) 只调 f();带参是 Lockable 的语义
        #(lock(f, ::Lockable) 才把受保护值传给 f),照搬过来会每次 MethodError
        msg = lock(() -> (flush(LOGIO); String(take!(LOGIO))), LOGGER[].lock)
        isempty(msg) || (open(file -> write(file, msg), logfile, "a+"); syncstates[IsNewLogging] = true)
    else
        msg = lock(() -> (flush(LOGIO); String(take!(LOGIO))), LOGGER[].lock)
        if !isempty(msg)
            open(logfile, "a+") do file
                msgsp = split(msg, '\n')
                for (i, s) in enumerate(msgsp)
                    s == "" && (msgsp[i] = "\n")
                    s == "\r" && (msgsp[i] = "\n\r")
                    isempty(rstrip(s)) || (msgsp[i] = string("from worker $(myid()): ", msgsp[i], '\n'))
                end
                write(file, string(msgsp...))
            end
            syncstates[IsNewLogging] = true
        end
    end
end

###### Load ######
remote_include(file) = remotecall_wait(include, workers()[1], file)

function gen_qtfunc(instrnm, quantity, cmdheader, cmdtype)
    ex = if cmdtype == "scpi"
        scpi_expr(instrnm, quantity, cmdheader)
    elseif cmdtype == "tsp"
        tsp_expr(instrnm, quantity, cmdheader)
    end
    remotecall_wait(eval, workers()[1], ex)
end

function scpi_expr(instrnm, quantity, scpistr)
    get = Symbol(instrnm, :_, quantity, :_get)
    occursin("?", scpistr) && return quote
        $get(instr) = query(instr, $scpistr)
    end
    scpistrs = split(scpistr, " ")
    exget = if length(scpistrs) == 1
        quote
            $get(instr) = query(instr, string($scpistr, "?"))
        end
    elseif length(scpistrs) == 2
        quote
            $get(instr) = query(instr, string($(scpistrs[1]), "? ", $(scpistrs[2])))
        end
    end
    set = Symbol(instrnm, :_, quantity, :_set)
    exset = if length(scpistrs) == 1
        quote
            $set(instr, val) = write(instr, string($scpistr, " ", val))
        end
    elseif length(scpistrs) == 2
        quote
            $set(instr, val) = write(instr, string($scpistr, ", ", val))
        end
    end
    return Expr(:block, exget, exset)
end

function tsp_expr(instrnm, quantity, tspstr)
    get = Symbol(instrnm, :_, quantity, :_get)
    tspstr[end-1:end] == "()" && return quote
        $get(instr) = query(instr, string("print(", $tspstr, ")"))
    end
    set = Symbol(instrnm, :_, quantity, :_set)
    ex = quote
        function $set(instr, val)
            write(instr, string($tspstr, "=", val))
        end
        function $get(instr)
            query(instr, string("print(", $tspstr, ")"))
        end
    end
    return ex
end

###### CPU Monitor ######
remote_set_libvisa(visapath) = timed_remotecall_wait(visapath -> set_libvisa(visapath), workers()[1], visapath)
remote_startcpu!() = timed_remotecall_wait(() -> start!(CPU), workers()[1]; timeout=4)
remote_stopcpu!() = timed_remotecall_wait(() -> stop!(CPU), workers()[1])
remote_cpumode!(mode) = timed_remotecall_wait(mode -> CPU.fast[] = mode, workers()[1], mode)
remote_connect!(addr) =
    timed_remotecall_wait(workers()[1], addr) do addr
        lock(instr -> connect!(CPU.resourcemanager[], instr), CPU.instrs[addr])
    end
remote_find_resources!() = remotecall_fetch(() -> find_resources(CPU), workers()[1])
remote_logout!(addr) = timed_remotecall_wait(addr -> logout!(CPU, addr), workers()[1], addr)
function remote_logout!()
    timed_remotecall_wait(workers()[1]) do
        for addr in collect(keys(CPU.instrs)) #快照遍历:logout! 会从 CPU.instrs 删除当前键
            logout!(CPU, addr)
        end
    end
end
remote_setbusy!(addr) = timed_remotecall_wait(addr -> setbusy!(CPU, addr), workers()[1], addr)
remote_unsetbusy!(addr) = timed_remotecall_wait(addr -> unsetbusy!(CPU, addr), workers()[1], addr)
remote_unsetbusy!() = timed_remotecall_wait(() -> unsetbusy!(CPU), workers()[1])
function remote_getcpuinfo()
    timed_remotecall_fetch(workers()[1]; timeout=1) do
        lock(CPU.lock) do
            Dict(
                :running => CPU.running[],
                :taskfailed => istaskfailed(CPU.processtask[]),
                :fast => CPU.fast[],
                :vecmode => CPU.vecmode[],
                :resourcemanager => CPU.resourcemanager[],
                :instrs => Dict(addr => lock(instr -> instr.name, instrlocked) for (addr, instrlocked) in CPU.instrs),
                :isconnected => Dict(addr => lock(isconnected, instrlocked) for (addr, instrlocked) in CPU.instrs),
                :controllers => CPU.controllers,
                :taskhandlers => CPU.taskhandlers,
                :taskbusy => CPU.taskbusy,
                :tasksfailed => Dict(addr => istaskfailed(task) for (addr, task) in CPU.tasks)
            )
        end
    end
end

###### QIC Server Monitor ######
remote_setport!(port) = timed_remotecall_wait(port -> QICSERVER.port = port, workers()[1], port)
remote_setmaxclients!(maxclients) = timed_remotecall_wait(maxclients -> QICSERVER.maxclients = maxclients, workers()[1], maxclients)
remote_setbuflen!(buflen) = timed_remotecall_wait(buflen -> QICSERVER.buflen = buflen, workers()[1], buflen)
remote_startserver!(buflen=4, attrlist=Dict()) = timed_remotecall_wait(() -> start!(QICSERVER; buflen, attrlist), workers()[1])
remote_stopserver!() = timed_remotecall_wait(() -> stop!(QICSERVER), workers()[1])
remote_servermode!(mode) = timed_remotecall_wait(mode -> QICSERVER.fast = mode, workers()[1], mode)
function remote_deleteclient!(addr, port)
    timed_remotecall_wait(workers()[1], addr, port) do addr, port
        lock(CLIENTSLOCK) do #与 accept 循环/handler 清理的 push!/deleteat! 互斥
            for c in QICSERVER.clients
                if string(c.addr) == string(addr) && c.port == port
                    c.connected = false
                    break
                end
            end
        end
    end
end
remote_servernewmsg!(hasnew) = timed_remotecall_wait(hasnew -> QICSERVER.newmsg = hasnew, workers()[1], hasnew)
remote_fetchserver() = timed_remotecall_fetch(() -> QICSERVER, workers()[1]; timeout=1)

###### Instrument Attribute ######
function getattr(addr::String, attrlist=Dict(); delete=true)
    if myid() == 1
        attr = timed_remotecall_fetch(() -> getattr_local(addr, attrlist; delete), workers()[1])
        return isnothing(attr) ? getattr_local(addr, attrlist; delete) : attr
    else
        return getattr_local(addr, attrlist; delete)
    end
end
function getattr_local(addr::String, attrlist=Dict(); delete=true)
    lock(CPU.lock) do
        haskey(CPU.instrs, addr) && return lock(instr -> instr.attr, CPU.instrs[addr])
        if haskey(attrlist, addr)
            attr = attrfromdict(attrlist[addr])
            isnothing(attr) || return attr
        end
        instrlocked = instrument("", addr)
        attr = lock(instr -> instr.attr, instrlocked)
        delete && delete_instr(addr)
        return attr
    end
end
function syncattr(attr, addr)
    timed_remotecall_wait(workers()[1], attr) do attr
        if haskey(CPU.instrs, addr)
            lock(CPU.instrs[addr]) do instr
                deepcopy!(instr.attr, attr)
            end
        end
    end
end
###### Remote Communication ######

function remote_write(instrnm, addr, cmd, buflen; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_wait(
        workers()[1], instrnm, addr, cmd, buflen; timeout=attr.timeoutw
    ) do instrnm, addr, cmd, buflen
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            login!(CPU, ct; attrlist)
            ct(write, CPU, cmd, Val(:write); timeout=attr.timeoutw)
        catch e
            @error(
                "[$(now())]\ninstrument communication failed!!!",
                instrument = string(instrnm, ": ", addr),
                command = cmd,
                exception = e
            )
            showbacktrace()
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_query(instrnm, addr, cmd, buflen; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, cmd, buflen; timeout=attr.timeoutw + attr.timeoutr
    ) do instrnm, addr, cmd, buflen
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            login!(CPU, ct; attrlist)
            ct(query, CPU, cmd, Val(:query); timeout=attr.timeoutw + attr.timeoutr)
        catch e
            @error(
                "[$(now())]\ninstrument communication failed!!!",
                instrument = string(instrnm, ": ", addr),
                command = cmd,
                exception = e
            )
            showbacktrace()
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_read(instrnm, addr, buflen; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_fetch(workers()[1], instrnm, addr, buflen; timeout=attr.timeoutr) do instrnm, addr, buflen
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            login!(CPU, ct; attrlist)
            ct(read, CPU, Val(:read); timeout=attr.timeoutr)
        catch e
            @error(
                "[$(now())]\ninstrument communication failed!!!",
                instrument = string(instrnm, ": ", addr),
                command = "read",
                exception = e
            )
            showbacktrace()
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_qtread(instrnm, addr, qtnm, buflen, timeout; attrlist=Dict())
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, qtnm, buflen, timeout; timeout=timeout
    ) do instrnm, addr, qtnm, buflen, timeout
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            getfunc = Symbol(instrnm, :_, qtnm, :_get) |> eval
            login!(CPU, ct; attrlist)
            ct(getfunc, CPU, Val(:read); timeout=timeout)
        catch e
            @error(
                "[$(now())]\ninstrument communication failed!!!",
                instrument = string(instrnm, ": ", addr),
                quantity = qtnm,
                exception = e
            )
            showbacktrace()
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_qtset(instrnm, addr, qtnm, sv, buflen, timeoutw, timeoutr; retreading=false, attrlist=Dict())
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, qtnm, sv, buflen, timeoutw, timeoutr; timeout=timeoutw + timeoutr
    ) do instrnm, addr, qtnm, sv, buflen, timeoutw, timeoutr
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            setfunc = Symbol(instrnm, :_, qtnm, :_set) |> eval
            getfunc = Symbol(instrnm, :_, qtnm, :_get) |> eval
            login!(CPU, ct; attrlist)
            ct(setfunc, CPU, sv, Val(:write); timeout=timeoutw)
            if retreading
                ct(CPU, Val(:read); timeout=timeoutr) do instr
                    sleep(instr.attr.querydelay)
                    getfunc(instr)
                end
            else
                string(sv)
            end
        catch e
            @error(
                "[$(now())]\ninstrument communication failed!!!",
                instrument = string(instrnm, ": ", addr),
                quantity = qtnm,
                exception = e
            )
            showbacktrace()
        finally
            logout!(CPU, ct)
        end
    end
end

###### 通信测试扩展(_ex 系列 + 驱动实测通道;AI 驱动迭代回路依赖它们读到错误根因) ######
# 与非 _ex 版本同通道,但 worker 侧错误不再只进日志:正常返回 (true, payload),
# 通信失败返回 (false, 错误文本);worker 层未捕获异常/超时由 timed_remotecall_fetch 返回 nothing,
# 调用方(bridge)以 `res isa Tuple` 判别。

function remote_write_ex(instrnm, addr, cmd, buflen; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, cmd, buflen; timeout=attr.timeoutw
    ) do instrnm, addr, cmd, buflen
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            login!(CPU, ct; attrlist)
            ct(write, CPU, cmd, Val(:write); timeout=attr.timeoutw)
            (true, "")
        catch e
            (false, sprint(showerror, e))
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_query_ex(instrnm, addr, cmd, buflen; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, cmd, buflen; timeout=attr.timeoutw + attr.timeoutr
    ) do instrnm, addr, cmd, buflen
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            login!(CPU, ct; attrlist)
            (true, string(ct(query, CPU, cmd, Val(:query); timeout=attr.timeoutw + attr.timeoutr)))
        catch e
            (false, sprint(showerror, e))
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_read_ex(instrnm, addr, buflen; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_fetch(workers()[1], instrnm, addr, buflen; timeout=attr.timeoutr) do instrnm, addr, buflen
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            login!(CPU, ct; attrlist)
            (true, string(ct(read, CPU, Val(:read); timeout=attr.timeoutr)))
        catch e
            (false, sprint(showerror, e))
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_qtread_ex(instrnm, addr, qtnm, buflen, timeout; attrlist=Dict())
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, qtnm, buflen, timeout; timeout=timeout
    ) do instrnm, addr, qtnm, buflen, timeout
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            getfunc = Symbol(instrnm, :_, qtnm, :_get) |> eval
            login!(CPU, ct; attrlist)
            (true, string(ct(getfunc, CPU, Val(:read); timeout=timeout)))
        catch e
            (false, sprint(showerror, e))
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_qtset_ex(instrnm, addr, qtnm, sv, buflen, timeoutw, timeoutr; attrlist=Dict())
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, qtnm, sv, buflen, timeoutw, timeoutr; timeout=timeoutw + timeoutr
    ) do instrnm, addr, qtnm, sv, buflen, timeoutw, timeoutr
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            setfunc = Symbol(instrnm, :_, qtnm, :_set) |> eval
            getfunc = Symbol(instrnm, :_, qtnm, :_get) |> eval
            login!(CPU, ct; attrlist)
            ct(setfunc, CPU, sv, Val(:write); timeout=timeoutw)
            reading = ct(CPU, Val(:read); timeout=timeoutr) do instr
                sleep(instr.attr.querydelay)
                getfunc(instr)
            end
            (true, string(reading))
        catch e
            (false, sprint(showerror, e))
        finally
            logout!(CPU, ct)
        end
    end
end

"按名调用驱动函数,量不必注册——AI 驱动迭代回路用它单测 <Name>_<qt>_get/set。
fname 是完整函数名(如 \"ILM200_heliumlevel_get\");kind 为 :get(无参调用,返回读数)或 :set(以 sv 调用)"
function remote_call_driver(instrnm, addr, fname, sv, kind, buflen, timeoutw, timeoutr; attrlist=Dict())
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, fname, sv, buflen, timeoutw, timeoutr; timeout=timeoutw + timeoutr
    ) do instrnm, addr, fname, sv, buflen, timeoutw, timeoutr
        ct = Controller(instrnm, addr; buflen=buflen)
        try
            f = Symbol(fname) |> eval
            login!(CPU, ct; attrlist)
            if kind == :get
                (true, string(ct(f, CPU, Val(:read); timeout=timeoutr)))
            else
                ct(f, CPU, sv, Val(:write); timeout=timeoutw)
                (true, "")
            end
        catch e
            (false, sprint(showerror, e))
        finally
            logout!(CPU, ct)
        end
    end
end

"单连接内顺序执行 write/query/read/sleep 步骤序列,返回完整 transcript——
多命令协议(先置控制模式再查询等)的实测通道;任一步失败即中止并带出已完成部分与错误文本。
steps 为 (op, arg) 二元组,op ∈ write/query/read/sleep(arg 为命令或秒数字符串)"
function remote_driver_probe(instrnm, addr, steps, buflen, timeoutw, timeoutr, outer_timeout; attrlist=Dict())
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, steps, buflen, timeoutw, timeoutr; timeout=outer_timeout
    ) do instrnm, addr, steps, buflen, timeoutw, timeoutr
        ct = Controller(instrnm, addr; buflen=buflen)
        out = String[]
        try
            login!(CPU, ct; attrlist)
            for (op, arg) in steps
                if op == "write"
                    ct(write, CPU, arg, Val(:write); timeout=timeoutw)
                    push!(out, "> write: $arg")
                elseif op == "query"
                    resp = ct(query, CPU, arg, Val(:query); timeout=timeoutw + timeoutr)
                    push!(out, "> query: $arg\n< " * string(resp))
                elseif op == "read"
                    resp = ct(read, CPU, Val(:read); timeout=timeoutr)
                    push!(out, "> read\n< " * string(resp))
                elseif op == "sleep"
                    sec = tryparse(Float64, arg) === nothing ? 0.0 : parse(Float64, arg)
                    sleep(sec)
                    push!(out, "> sleep: $(arg)s")
                else
                    push!(out, "> unknown op: $op")
                end
            end
            (true, join(out, "\n"))
        catch e
            (false, join(out, "\n") * "\nFAILED after the steps above: " * sprint(showerror, e))
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_qtsweep(
    instrnm, addr, qtnm, sweeplist, buflen, timeoutw, timeoutr, delay, qt;
    channelsize=512, packsize=6, retreading=false, attrlist=Dict()
)
    qt.issweeping = true
    qt.presenti = 0
    qt.elapsedtime = 0.0
    sweep_c = Channel{Vector{String}}(channelsize)
    sweep_rc = RemoteChannel(() -> sweep_c)
    idxbuf = SharedVector{Int}(1)
    timebuf = SharedVector{Float64}(1)
    sweepcalltask = @async @trycatch "remote sweeping task failed!!!" remotecall_wait(
        workers()[1], instrnm, addr, sweeplist, sweep_rc, qtnm, delay, idxbuf, timebuf
    ) do instrnm, addr, sweeplist, sweep_rc, qtnm, delay, idxbuf, timebuf
        ctpair = lock(SWEEPCTSLOCK) do #SWEEPCTS 初始化/查取原子化
            haskey(SWEEPCTS, instrnm) || (SWEEPCTS[instrnm] = Dict())
            haskey(SWEEPCTS[instrnm], addr) || (SWEEPCTS[instrnm][addr] = Dict())
            if haskey(SWEEPCTS[instrnm][addr], qtnm)
                SWEEPCTS[instrnm][addr][qtnm][1][] = true
            else
                SWEEPCTS[instrnm][addr][qtnm] = (Ref(true), Controller(instrnm, addr; buflen=buflen))
            end
            SWEEPCTS[instrnm][addr][qtnm]
        end
        sweep_lc = Channel{String}(channelsize)
        login!(CPU, ctpair[2]; quiet=false, attrlist)
        try
            setfunc = Symbol(instrnm, :_, qtnm, :_set) |> eval
            getfunc = Symbol(instrnm, :_, qtnm, :_get) |> eval
            @sync begin
                sweeptask = @async @trycatch "sweeping task failed!!!" begin
                    tstart = time()
                    for (i, sv) in enumerate(sweeplist)
                        ctpair[1][] || break
                        ctpair[2](setfunc, CPU, string(sv), Val(:write); timeout=timeoutw)
                        sleep(delay)
                        put!(sweep_lc, retreading ? ctpair[2](getfunc, CPU, Val(:read); timeout=timeoutr) : string(sv))
                        idxbuf[1] = i
                        timebuf[1] = time() - tstart
                    end
                end
                @async @trycatch "transfering sweeping data failed!!!" while !istaskdone(sweeptask) || isready(sweep_lc)
                    isready(sweep_lc) ? put!(sweep_rc, packtake!(sweep_lc, packsize)) : sleep(delay / 2)
                end
            end
        catch e
            @error(
                "[$(now())]\ninstrument communication failed!!!",
                instrument = string(instrnm, ": ", addr),
                quantity = qtnm,
                exception = e
            )
            showbacktrace()
        finally
            logout!(CPU, ctpair[2]; quiet=false)
            ctpair[1][] = false
        end
    end
    ## local
    while !istaskdone(sweepcalltask) || isready(sweep_rc)
        qt.issweeping || timed_remotecall_wait(workers()[1], instrnm, addr, qtnm) do instrnm, addr, qtnm
            lock(SWEEPCTSLOCK) do
                haskey(SWEEPCTS, instrnm) && haskey(SWEEPCTS[instrnm], addr) &&
                haskey(SWEEPCTS[instrnm][addr], qtnm) && (SWEEPCTS[instrnm][addr][qtnm][1][] = false)
            end
        end
        isready(sweep_rc) ? for val in take!(sweep_rc)
            qt.read = val
            qt.presenti = idxbuf[1]
            qt.elapsedtime = timebuf[1]
        end : sleep(delay / 2)
    end
    qt.issweeping = false
end

function remote_idn_get(addr; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_fetch(workers()[1], addr; timeout=attr.timeoutr) do addr
        ct = Controller("", addr; buflen=1)
        try
            login!(CPU, ct; attrlist)
            return ct(idn_get, CPU, Val(:read); timeout=attr.timeoutr)
        catch e
            @error(
                "[$(now())]\ninstrument communication failed during idn_get!!!",
                instrument_address = addr,
                exception = e
            )
            showbacktrace()
        finally
            logout!(CPU, ct)
        end
    end
end

###### Auto Refresh ######

putinput!(instrnm, addr, qtnm, timeoutr) = put!(REFRESHINRC, (instrnm, addr, qtnm, timeoutr))
takeoutput!() = take!(REFRESHOUTRC)
isoutputready() = isready(REFRESHOUTRC)
function remote_startrefresh(buflen=4; attrlist=Dict())
    remote_do(
        workers()[1], REFRESHINRC, REFRESHOUTRC, SYNCSTATES, buflen
    ) do REFRESHINRC, REFRESHOUTRC, SYNCSTATES, buflen
        SYNCSTATES[IsRefreshing] = true
        REFRESHTASK[] = errormonitor(
            @spawn_record "remote instrument autorefresh task" while SYNCSTATES[IsRefreshing]
                if isready(REFRESHINRC)
                    instrnm, addr, qtnm, timeoutr = take!(REFRESHINRC)
                    haskey(REFRESHCTS, instrnm) || (REFRESHCTS[instrnm] = Dict())
                    if !haskey(REFRESHCTS[instrnm], addr)
                        REFRESHCTS[instrnm][addr] = Controller(instrnm, addr; buflen=buflen)
                    end
                    ct = REFRESHCTS[instrnm][addr]
                    try
                        getfunc = Symbol(instrnm, :_, qtnm, :_get) |> eval
                        login!(CPU, ct; attrlist)
                        read = ct(getfunc, CPU, Val(:read); timeout=timeoutr)
                        put!(REFRESHOUTRC, (instrnm, addr, qtnm, read))
                    catch e
                        @error(
                            "[$(now())]\ninstrument communication failed!!!",
                            instrument = string(instrnm, ": ", addr),
                            quantity = qtnm,
                            exception = e
                        )
                        logout!(CPU, ct)
                        showbacktrace()
                    end
                    yield()
                else
                    sleep(0.001)
                end
            end
        )
        sleep(0.1)
        if istaskstarted(REFRESHTASK[])
            @info "remote instrument autorefresh task started"
        else
            @warn "remote instrument autorefresh task not started"
        end
    end
end
function remote_stoprefresh()
    SYNCSTATES[IsRefreshing] = false
    remotecall_wait(workers()[1]) do
        isassigned(REFRESHTASK) || return nothing
        sleep(0.1)
        istaskdone(REFRESHTASK[]) || schedule(REFRESHTASK[], "Stop remote refresh"; error=true)
        if istaskdone(REFRESHTASK[])
            @info "remote instrument autorefresh task stopped"
        else
            @warn "remote instrument autorefresh task not stopped"
        end
    end
end

###### Run Task ######
function remote_continue()
    remote_do(workers()[1]) do
        lock(() -> notify(BLOCK), BLOCK)
    end
end

function remote_check_instr(instrnm, addr, buflen, retryconnecttimes, retrysendtimes; attrlist=Dict())
    attr = getattr(addr, attrlist)
    timed_remotecall_fetch(
        workers()[1], instrnm, addr, buflen, retryconnecttimes, retrysendtimes; timeout=attr.timeoutr
    ) do instrnm, addr, buflen, retryconnecttimes, retrysendtimes
        ct = Controller(
            instrnm, addr;
            buflen=buflen,
            busytimeout=attr.timeoutr * retryconnecttimes * retrysendtimes
        )
        try
            login!(CPU, ct; attrlist)
            ct(idn_get, CPU, Val(:read); timeout=attr.timeoutr)
            return ct, true
        catch e
            @error(
                "[$(now())]\nincorrect instrument settings!!!",
                instrument = string(instrnm, ": ", addr),
                exception = e
            )
            showbacktrace()
            return nothing, false
        finally
            logout!(CPU, ct)
        end
    end
end

function remote_def_prog(func)
    timed_remotecall_wait(workers()[1], func, SYNCSTATES; timeout=60) do func, SYNCSTATES
        try
            eval(func)
        catch e
            SYNCSTATES[IsDAQTaskDone] = true
            @error "[$(now())]\nerrors in program definition!!!" exception = e
            showbacktrace()
        end
    end
end

function remote_runtask(rn)
    remote_do(
        workers()[1], DATABUFRC, PROGRESSRC, EXTRADATABUFRC, SYNCSTATES, rn
    ) do databuf_rc, progress_rc, extradatabuf_rc, syncstates, rn
        try
            remote_do_block(databuf_rc, progress_rc, extradatabuf_rc, syncstates, rn)
        catch e
            syncstates[IsDAQTaskDone] = true
            @error "[$(now())]\nexecuting program failed!!!" exception = e
            showbacktrace()
        end
    end
end

isready_databufrc() = isready(DATABUFRC)
isready_extradatabufrc() = isready(EXTRADATABUFRC)
isready_progressrc() = isready(PROGRESSRC)

take_databufrc!() = take!(DATABUFRC)
take_extradatabufrc!() = take!(EXTRADATABUFRC)
take_progressrc!() = take!(PROGRESSRC)
