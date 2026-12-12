# ============================================================================
# 应用内更新(仿 WebDashboard 平铺模式,无独立 module)
#
# 流程:检查 GitHub Releases → 后台按"安装形态"下载对应产物到安装根目录 → 用户点
# "退出并安装"走正常退出路径 → 启动器链(runapp.cmd → update.cmd)一次性应用全部
# 更新并重启。安装是纯文件覆盖、不跑 Julia;补丁携带的预编译缓存配合构建侧
# 的源码树 mtime 规范化(build_portable.jl),安装后启动零重编译。
#
# 安装形态(installform(),启动器设置 QInsControlRoot 标定根目录):
#   :portable 便携 zip(depot 形态)—— 补丁链 QInsControl-Patch-v{A}_to_v{B}-*.zip
#   :appzip   app 全量包(build_portable --app)—— QInsControl-App-v*.zip 整包替换;
#             app 代码全在 sys.dll,无小补丁可打,更新=整包
#   :appsetup Inno Setup 安装版 —— QInsControl-Setup-v*.exe,退出后拉起安装器
#   nothing   开发环境/未知布局 → 降级"打开发布页"
#
# 资产命名约定(随 GitHub Release 分发):
#   QInsControl-Patch-v{A}_to_v{B}-<时间戳>.zip   (make_patch.jl 生成,便携补丁)
#   QInsControl-App-v{X}-<时间戳>.zip             (build_portable --app --zip)
#   QInsControl-Setup-v{X}.exe                    (Inno Setup 手工产物)
# ============================================================================

const PatchInfo = NamedTuple{
    (:from, :to, :name, :url, :size),
    Tuple{VersionNumber, VersionNumber, String, String, Int}
}

#资产名里的版本号解析失败(畸形命名)返回 nothing,调用方跳过该资产
tryparsever(s::AbstractString) = try VersionNumber(s) catch; nothing end

const UPDSTATE = Lockable(Dict{Symbol, Any}(
    :phase => :idle,   # idle/checking/ready/unsupported/downloading/downloaded/failed
    :latest => VersionNumber(0),
    :chain => PatchInfo[],
    :item => 0,        # 正在下载第几个补丁
    :done => 0,        # 当前补丁已收字节
    :total => 0,       # 当前补丁总字节
    :reason => "",     # ready 且链为空时的说明(已最新/断链需整包)
    :err => "",        # 失败原因
))

"安装根目录:启动器设 QInsControlRoot(各形态通用);旧便携版回退 Assets 父目录。开发环境返回 nothing"
function installroot()
    root = haskey(ENV, "QInsControlRoot") ? normpath(ENV["QInsControlRoot"]) :
        haskey(ENV, "QInsControlAssets") ? normpath(joinpath(ENV["QInsControlAssets"], "..")) :
        normpath(joinpath(@__DIR__, "..", ".."))
    # 是"安装形态"才认:更新器(update.cmd)或 create_app 布局(bin/QInsControl.exe)
    return (isfile(joinpath(root, "update.cmd")) || isfile(joinpath(root, "bin", "QInsControl.exe"))) ?
        root : nothing
end

"安装形态::portable(便携补丁链)/:appzip(app 全量包)/:appsetup(安装包)/nothing(开发环境)"
function installform()
    root = installroot()
    isnothing(root) && return nothing
    isfile(joinpath(root, "bin", "QInsControl.exe")) || return :portable
    return isfile(joinpath(root, "update.cmd")) ? :appzip : :appsetup
end

"从 GitHub Releases 解析从当前版本到最新版本的补丁链,结果写 UPDSTATE(后台执行)"
function checkupdate!()
    phase = lock(st -> st[:phase], UPDSTATE)
    (phase == :checking || phase == :downloading) && return
    form = installform()
    isnothing(form) && return lock(st -> st[:phase] = :unsupported, UPDSTATE)
    lock(st -> begin
        st[:phase] = :checking
        st[:reason] = ""
        st[:err] = ""
    end, UPDSTATE)
    dorender()
    @spawn_record "update: check" begin
        for i in 1:6
            try
                rels = releases("FaresX/QInsControl.jl"; params = Dict("per_page" => 100))[1]  # GitHub.jl 5.14:per_page 走 params 查询串
                tags = VersionNumber[]
                patches = Dict{VersionNumber, PatchInfo}()   # :portable 补丁链(按 from 索引)
                packages = Dict{VersionNumber, PatchInfo}()  # :appzip/:appsetup 全量包(按版本索引)
                for rel in rels
                    rel.tag_name === nothing && continue
                    v = try
                        VersionNumber(rel.tag_name)
                    catch
                        continue
                    end
                    push!(tags, v)
                    rel.assets === nothing && continue
                    for a in rel.assets
                        name = string(get(a, "name", ""))
                        info = (to = v, name = name, url = string(a["browser_download_url"]),
                                size = Int(get(a, "size", 0)))
                        if form == :portable
                            # 版本捕获用 (\d+(?:\.\d+)*) 而非 [\d.]* :后者会把 ".exe"/时间戳前的
                            # 尾点吞进版本号(Setup-v0.8.0.exe → "0.8.0."),VersionNumber 解析抛错
                            m = match(r"^QInsControl-Patch-v(\d+(?:\.\d+)*)_to_v(\d+(?:\.\d+)*)", name)
                            m === nothing && continue
                            from = tryparsever(m.captures[1])
                            to = tryparsever(m.captures[2])
                            (isnothing(from) || isnothing(to)) && continue
                            patches[from] = merge(info, (from = from, to = to,))
                        else
                            # 全量包形态:appzip 取 App 整包,setup 取安装器;版本键后写覆盖前写
                            rx = form == :appzip ? r"^QInsControl-App-v(\d+(?:\.\d+)*)" :
                                 r"^QInsControl-Setup-v(\d+(?:\.\d+)*)"
                            m = match(rx, name)
                            m === nothing && continue
                            to = tryparsever(m.captures[1])
                            isnothing(to) && continue
                            packages[to] = merge(info, (from = to, to = to,))
                        end
                    end
                end
                cur = FILEINFO["QInsControl version"]
                latest = isempty(tags) ? cur : max(tags...)
                chain = PatchInfo[]
                if form == :portable
                    # 沿 _to_ 链从当前版本走到最新;中途断链则停(只拿到能连上的前缀)
                    v = cur
                    while v < latest
                        p = get(patches, v, nothing)
                        p === nothing && break
                        push!(chain, p)
                        v = p.to
                    end
                else
                    # 全量包:一步跳到可用的最新版(app 代码全在 sys.dll,没有小补丁可打)
                    best = nothing
                    for (_, p) in packages
                        p.to > cur && (isnothing(best) || p.to > best.to) && (best = p)
                    end
                    isnothing(best) || push!(chain, merge(best, (from = cur,)))
                end
                reason = ""
                if latest <= cur
                    reason = mlstr("already the latest version!")
                elseif isempty(chain)
                    reason = mlstr("no patch chain from this version, please download the full package from the release page")
                end
                STATES[NewVersion] = latest > cur
                lock(st -> begin
                    st[:latest] = latest
                    st[:chain] = chain
                    st[:reason] = reason
                    st[:phase] = :ready
                    st[:err] = ""
                end, UPDSTATE)
                break
            catch e
                i == 6 && begin
                    @warn "[$(now())]\nfailed to check new version" exception = e
                    lock(st -> begin
                        st[:phase] = :failed
                        st[:err] = sprint(showerror, e)
                    end, UPDSTATE)
                end
                sleep(1)
            finally
                dorender()
            end
        end
    end
    return nothing
end

"依次下载 UPDSTATE 里的更新链(后台执行;完成后由启动器链在退出后安装)"
function startdownload!()
    root = installroot()
    form = installform()
    ph, nchain = lock(st -> (st[:phase], length(st[:chain])), UPDSTATE)
    (isnothing(root) || ph != :ready || nchain == 0) && return
    # 安装包形态下载到临时目录(安装根可能在 Program Files 不可写),退出后拉起安装器;
    # 便携/appzip 下到安装根,退出后由启动器链的 update.cmd 就地应用
    destroot = form == :appsetup ? tempdir() : root
    lock(st -> begin
        st[:phase] = :downloading
        st[:err] = ""
    end, UPDSTATE)
    dorender()
    @spawn_record "update: download" begin
        try
            n = lock(st -> length(st[:chain]), UPDSTATE)
            for i in 1:n
                nt = lock(st -> st[:chain][i], UPDSTATE)
                lock(st -> begin
                    st[:item] = i
                    st[:done] = 0
                    st[:total] = nt.size
                end, UPDSTATE)
                dorender()
                dest = joinpath(destroot, nt.name)
                part = dest * ".part"
                isfile(part) && rm(part; force = true)
                Downloads.download(nt.url, part; progress = (total, now) -> begin
                    # total==0(分块传输无长度)时保留资产元数据里的标称大小
                    lock(st -> begin
                        st[:done] = now
                        total == 0 || (st[:total] = total)
                    end, UPDSTATE)
                    dorender()
                end)
                mv(part, dest; force = true)
            end
            lock(st -> st[:phase] = :downloaded, UPDSTATE)
            toast(:success, mlstr("updates downloaded!"), mlstr("they will be installed automatically after exit"))
        catch e
            @warn "[$(now())]\nfailed to download updates" exception = e
            lock(st -> begin
                st[:phase] = :failed
                st[:err] = sprint(showerror, e)
            end, UPDSTATE)
            toast(:error, mlstr("failed to download updates"), sprint(showerror, e))
        finally
            dorender()
        end
    end
    return nothing
end

"退出时的安装准备:安装包形态(:appsetup)写等待脚本并派发 —— 退出后拉起安装器;其余形态由启动器链处理"
function applyonexit!()
    installform() == :appsetup || return nothing
    setups = filter(isfile, [joinpath(tempdir(), nt.name) for nt in lock(st -> copy(st[:chain]), UPDSTATE)])
    isempty(setups) && return nothing
    #批处理内容保持纯 ASCII:cmd 按系统代码页(简中 Windows 默认 936/GBK)读 .cmd,含中文的
    #rem 注释或绝对路径(用户名含中文时 %TEMP% 非 ASCII)会被按错误编码解读,安装器找不到(实测)。
    #脚本与安装包同在 tempdir(),改用 %~dp0(脚本自身目录)定位:它由 cmd 在运行时按实际文件系统
    #路径展开,与批处理文件的字节编码无关;文件名来自 Release 资产命名约定,恒为 ASCII
    body = IOBuffer()
    println(body, "@echo off")
    println(body, "rem wait for QInsControl to exit, then run each installer (generated by Updater.applyonexit!)")
    println(body, ":wait")
    println(body, "tasklist /FI \"IMAGENAME eq QInsControl.exe\" 2>nul | \"%SystemRoot%\\System32\\find.exe\" /I \"QInsControl.exe\" >nul")
    println(body, "if not errorlevel 1 (")
    println(body, "    \"%SystemRoot%\\System32\\timeout.exe\" /t 2 /nobreak >nul")
    println(body, "    goto wait")
    println(body, ")")
    for s in setups
        println(body, "start \"\" \"%~dp0", basename(s), "\"")
    end
    script = joinpath(tempdir(), "QInsControlSetupApply.cmd")
    write(script, replace(String(take!(body)), "\n" => "\r\n"))
    run(`cmd /c start "" /min $script`; wait = false)
    nothing
end
