@kwdef mutable struct DataPlot
    name::String = ""
    showplot::Bool = false
    plot::QPlot = QPlot()
    dtpk::DataPicker = DataPicker()
    showdtpk::Bool = false
end

#DAQ 绘图树：复用通用结构 Tree{DataPlot}（见 GenericUtilities/Tree.jl）
#根节点 children 为顶层绘图与一级分类，分类 children 全为 plot 叶子
plotleaves(root::Tree{DataPlot}) = leafvalues(root) #按树遍历顺序展开所有 plot

let
    copydataplot::DataPlot = DataPlot()
    pendingdels = Tuple{Int,Int}[] #树版待删 (gi,pi),遍历外统一应用
    global function edit(dtps::Vector{DataPlot}, datastr, datafloat=Dict())
        isdelplot = false
        delplot_i = 0
        isrename = false
        delpending = Int[]      #确认删除的索引,循环后统一删(遍历中 deleteat! 会跳过相邻元素)
        swappending = NTuple{2,Int}[] #拖拽交换 (i, payload_i),循环后统一应用
        CImGui.BeginChild("DataPlots", (0, 0), true)
        for (i, dtp) in enumerate(dtps)
            if i == 1
                ccpos = CImGui.GetCursorScreenPos()
                CImGui.SetCursorScreenPos(ccpos.x, ccpos.y + unsafe_load(IMGUISTYLE.ItemSpacing.y) / 2)
            end
            CImGui.PushStyleVar(CImGui.ImGuiStyleVar_SelectableTextAlign, (0.5, 0.5))
            @c CImGui.Selectable(
                stcstr(MORESTYLE.Icons.Plot, " ", mlstr("Plot"), " ", i, " ", dtp.name, "###plot", i), &dtp.showplot, 0,
                (Cfloat(0), CImGui.GetFrameHeight() - unsafe_load(IMGUISTYLE.ItemSpacing.y))
            )
            CImGui.PopStyleVar()
            i == length(dtps) || CImGui.Spacing()
            CImGui.Indent()
            if CImGui.BeginDragDropSource(0)
                @c CImGui.SetDragDropPayload("Swap DataPlot", &i, sizeof(Cint))
                CImGui.Text(stcstr(mlstr("Plot"), " ", i, " ", dtp.name))
                CImGui.EndDragDropSource()
            end
            if CImGui.BeginDragDropTarget()
                payload = CImGui.AcceptDragDropPayload("Swap DataPlot")
                if payload != C_NULL && unsafe_load(payload).DataSize == sizeof(Cint)
                    payload_i = unsafe_load(Ptr{Cint}(unsafe_load(payload).Data))
                    i != payload_i && push!(swappending, (i, payload_i))
                end
                CImGui.EndDragDropTarget()
            end
            CImGui.Unindent()
            if CImGui.BeginPopupContextItem()
                if CImGui.MenuItem(stcstr(MORESTYLE.Icons.Plot, " ", mlstr("Select Data")))
                    dtp.showdtpk = true
                end
                CImGui.Separator()
                if dtp.showplot && CImGui.MenuItem(stcstr(MORESTYLE.Icons.Update, " ", mlstr("Update")))
                    dtp.dtpk.update = true
                    syncplotdata(dtp.plot, dtp.dtpk, datastr, datafloat)
                end
                if CImGui.MenuItem(stcstr(MORESTYLE.Icons.Copy, " ", mlstr("Copy")))
                    copydataplot = deepcopy(dtp)
                end
                CImGui.MenuItem(stcstr(MORESTYLE.Icons.Paste, " ", mlstr("Paste"))) && insert!(dtps, i, copydataplot)
                CImGui.Separator()
                CImGui.MenuItem(stcstr(MORESTYLE.Icons.Rename, " ", mlstr("Rename"))) && (isrename = true)
                if CImGui.MenuItem(stcstr(MORESTYLE.Icons.Delete, " ", mlstr("Delete")))
                    isdelplot = true
                    delplot_i = i
                end
                CImGui.EndPopup()
            end
            isdelplot && delplot_i == i && CImGui.OpenPopup(stcstr("##delete plot", i))
            if YesNoDialog(
                stcstr("##delete plot", i),
                mlstr("Confirm delete?"),
                CImGui.ImGuiWindowFlags_AlwaysAutoResize
            )
                length(dtps) > 1 && (rmplot!(dtp.plot); push!(delpending, i))
            end
            isrename && (CImGui.OpenPopup(stcstr("rename plot", i));
            isrename = false)
            if CImGui.BeginPopup(stcstr("rename plot", i))
                @c InputTextRSZ(stcstr(MORESTYLE.Icons.Plot, " ", mlstr("Plot"), " ", i, "###plot", i), &dtp.name)
                CImGui.EndPopup()
            end
        end
        isempty(delpending) || deleteat!(dtps, unique!(sort!(delpending)))
        for (i, payload_i) in swappending
            insert!(dtps, i, dtps[payload_i])
            deleteat!(dtps, payload_i < i ? payload_i : payload_i + 1)
        end
        CImGui.EndChild()
    end

    #渲染单个 plot 叶子节点（i 为树遍历顺序的平铺索引；gi 为分类索引，0 表示顶层；pi 为分类内索引）
    function renderplotnode(root::Tree{DataPlot}, node::Tree{DataPlot}, i::Int, gi::Int, pi::Int, datastr, datafloat=Dict())
        dtp = node.value
        isrename = false
        isdelplot = false
        CImGui.PushStyleVar(CImGui.ImGuiStyleVar_SelectableTextAlign, (0.5, 0.5))
        @c CImGui.Selectable(
            stcstr(MORESTYLE.Icons.Plot, " ", mlstr("Plot"), " ", i, " ", dtp.name, "###plot", i), &dtp.showplot, 0,
            (Cfloat(0), CImGui.GetFrameHeight() - unsafe_load(IMGUISTYLE.ItemSpacing.y))
        )
        CImGui.PopStyleVar()
        CImGui.OpenPopupOnItemClick(stcstr("daq plot menu", i))
        CImGui.Spacing()
        if CImGui.BeginDragDropSource(0)
            dp = TreeDragPayload(Cint(gi), Cint(pi))
            @c CImGui.SetDragDropPayload("Move DAQPlot", &dp, sizeof(TreeDragPayload))
            CImGui.Text(stcstr(mlstr("Plot"), " ", i, " ", dtp.name))
            CImGui.EndDragDropSource()
        end
        if CImGui.BeginDragDropTarget()
            payload = CImGui.AcceptDragDropPayload("Move DAQPlot")
            if payload != C_NULL && unsafe_load(payload).DataSize == sizeof(TreeDragPayload)
                d = unsafe_load(Ptr{TreeDragPayload}(unsafe_load(payload).Data))
                #拖到绘图上：进目标所在容器插到目标前（组内绘图同样直接进组，与 block 编辑器一致）
                moveleaf!(root, Int(d.group), Int(d.index), gi, pi)
            end
            payload = CImGui.AcceptDragDropPayload("Move DAQPlotGroup")
            if payload != C_NULL && unsafe_load(payload).DataSize == sizeof(TreeDragPayload)
                d = unsafe_load(Ptr{TreeDragPayload}(unsafe_load(payload).Data))
                #分类拖到叶子上：按平铺顺序插到目标之前（组内目标落到该分类之前）
                insertgrouporder!(root, Int(d.index), gi, pi)
            end
            CImGui.EndDragDropTarget()
        end
        if CImGui.BeginPopup(stcstr("daq plot menu", i))
            if CImGui.MenuItem(stcstr(MORESTYLE.Icons.Plot, " ", mlstr("Select Data")))
                dtp.showdtpk = true
            end
            CImGui.Separator()
            if dtp.showplot && CImGui.MenuItem(stcstr(MORESTYLE.Icons.Update, " ", mlstr("Update")))
                dtp.dtpk.update = true
                syncplotdata(dtp.plot, dtp.dtpk, datastr, datafloat)
            end
            if CImGui.MenuItem(stcstr(MORESTYLE.Icons.Copy, " ", mlstr("Copy")))
                copydataplot = deepcopy(dtp)
            end
            if CImGui.MenuItem(stcstr(MORESTYLE.Icons.Paste, " ", mlstr("Paste")))
                container = gi == 0 ? root : root.children[gi]
                insert!(container.children, pi, Tree(copydataplot))
            end
            CImGui.Separator()
            CImGui.MenuItem(stcstr(MORESTYLE.Icons.Rename, " ", mlstr("Rename"))) && (isrename = true)
            CImGui.MenuItem(stcstr(MORESTYLE.Icons.Delete, " ", mlstr("Delete"))) && (isdelplot = true)
            CImGui.EndPopup()
        end
        # 删除（至少保留一个 plot）——只记录,遍历外统一删:父循环正在迭代 children,中途 deleteat! 会跳过兄弟节点
        isdelplot && (CImGui.OpenPopup(stcstr("##delete plot", i));
        isdelplot = false)
        if YesNoDialog(
            stcstr("##delete plot", i),
            mlstr("Confirm delete?"),
            CImGui.ImGuiWindowFlags_AlwaysAutoResize
        )
            length(plotleaves(root)) > 1 && (rmplot!(dtp.plot);
            push!(pendingdels, (gi, pi)))
        end
        # 重命名
        isrename && (CImGui.OpenPopup(stcstr("rename plot", i));
        isrename = false)
        if CImGui.BeginPopup(stcstr("rename plot", i))
            @c InputTextRSZ(stcstr(MORESTYLE.Icons.Plot, " ", mlstr("Plot"), " ", i, "###plot", i), &dtp.name)
            CImGui.EndPopup()
        end
    end

    #渲染一级分类节点，返回更新后的叶子索引
    function renderplotgroup(root::Tree{DataPlot}, group::Tree{DataPlot}, gi::Int, leaf_i::Int, datastr, datafloat=Dict())
        isrenamegroup = false
        isdelgroup = false
        # group.open = CImGui.TreeNodeEx(
        #     stcstr(group.open ? ICONS.ICON_FOLDER_OPEN : ICONS.ICON_FOLDER, " ", group.name, "###daqplots_group", gi),
        #     group.open ? CImGui.ImGuiTreeNodeFlags_DefaultOpen : Cint(0)
        # )
        CImGui.PushStyleColor(CImGui.ImGuiCol_Header, MORESTYLE.Colors.PanelBg)
        group.open = CImGui.CollapsingHeader(
            stcstr(group.open ? ICONS.ICON_FOLDER_OPEN : ICONS.ICON_FOLDER, " ", group.name, "###daqplots_group", gi)
        )
        CImGui.PopStyleColor()
        #在 TreeNode ID 作用域内捕获右键点击，展开态下 OpenPopupOnItemClick 会因作用域不一致而失效
        isgroupmenu = CImGui.IsItemHovered() && CImGui.IsMouseClicked(1)
        if CImGui.BeginDragDropSource(0)
            dp = TreeDragPayload(Cint(0), Cint(gi))
            @c CImGui.SetDragDropPayload("Move DAQPlotGroup", &dp, sizeof(TreeDragPayload))
            CImGui.Text(group.name)
            CImGui.EndDragDropSource()
        end
        if CImGui.BeginDragDropTarget()
            payload = CImGui.AcceptDragDropPayload("Move DAQPlot")
            if payload != C_NULL && unsafe_load(payload).DataSize == sizeof(TreeDragPayload)
                d = unsafe_load(Ptr{TreeDragPayload}(unsafe_load(payload).Data))
                #只有拖到组头上时 Ctrl 才进组（插到组尾）；无 Ctrl 插到该组之前的顶层位置，与 block 编辑器一致
                if unsafe_load(CImGui.GetIO().KeyCtrl)
                    moveleaf!(root, Int(d.group), Int(d.index), gi, length(group.children) + 1)
                else
                    insertleafbeforegroup!(root, Int(d.group), Int(d.index), gi)
                end
            end
            payload = CImGui.AcceptDragDropPayload("Move DAQPlotGroup")
            if payload != C_NULL && unsafe_load(payload).DataSize == sizeof(TreeDragPayload)
                d = unsafe_load(Ptr{TreeDragPayload}(unsafe_load(payload).Data))
                movegroup!(root, Int(d.index), gi)
            end
            CImGui.EndDragDropTarget()
        end
        if group.open
            for (pi, pnode) in enumerate(group.children)
                leaf_i += 1
                renderplotnode(root, pnode, leaf_i, gi, pi, datastr, datafloat)
            end
            # CImGui.TreePop()
            CImGui.SeparatorText("")
        else
            leaf_i += length(group.children)
        end
        # 分类右键菜单（与 BeginPopup 同处父级作用域）
        isgroupmenu && CImGui.OpenPopup(stcstr("daq plot group menu", gi))
        if CImGui.BeginPopup(stcstr("daq plot group menu", gi))
            CImGui.MenuItem(stcstr(MORESTYLE.Icons.Rename, " ", mlstr("Rename"))) && (isrenamegroup = true)
            CImGui.MenuItem(stcstr(MORESTYLE.Icons.Delete, " ", mlstr("Delete"))) && (isdelgroup = true)
            CImGui.EndPopup()
        end
        # 分类重命名
        isrenamegroup && (CImGui.OpenPopup(stcstr("rename daq plot group", gi));
        isrenamegroup = false)
        if CImGui.BeginPopup(stcstr("rename daq plot group", gi))
            @c InputTextRSZ(
                stcstr(ICONS.ICON_FOLDER, " ", mlstr("Group"), "###daqplots_group", gi),
                &group.name
            )
            CImGui.EndPopup()
        end
        # 是否删除分类（分类内 plot 移回顶层）
        isdelgroup && (CImGui.OpenPopup(stcstr("##if delete daqplotgroup", gi));
        isdelgroup = false)
        if YesNoDialog(
            stcstr("##if delete daqplotgroup", gi),
            mlstr("Move plots in group to top level?"),
            CImGui.ImGuiWindowFlags_AlwaysAutoResize
        )
            ungroup!(root, gi)
        end
        leaf_i
    end

    #树形编辑 DAQ 绘图树（与 task 树同模式：一级分类 + plot 叶子，支持拖拽重排）
    global function edit(root::Tree{DataPlot}, datastr, datafloat=Dict())
        # 同 daqtasks:卡片内去边框、留内边距
        # CImGui.BeginChild("DAQPlotTree", (0, 0), CImGui.ImGuiChildFlags_AlwaysUseWindowPadding)
        firstitem = true
        leaf_i = 0
        empty!(pendingdels)
        for (ci, child) in enumerate(root.children)
            if firstitem
                ccpos = CImGui.GetCursorScreenPos()
                CImGui.SetCursorScreenPos(ccpos.x, ccpos.y + unsafe_load(IMGUISTYLE.ItemSpacing.y) / 2)
                firstitem = false
            end
            if child.isgroup
                leaf_i = renderplotgroup(root, child, ci, leaf_i, datastr, datafloat)
            else
                leaf_i += 1
                renderplotnode(root, child, leaf_i, 0, ci, datastr, datafloat)
            end
        end
        #应用树形版待删项:gi、pi 均降序删除,高索引先删不扰动未删的低索引
        sort!(pendingdels; rev=true)
        for (gi, pi) in pendingdels
            gi != 0 && gi > length(root.children) && continue
            container = gi == 0 ? root : root.children[gi]
            pi <= length(container.children) && deleteat!(container.children, pi)
        end
        # CImGui.EndChild()
    end

    global pasteplot!(dtps::Vector{DataPlot}) = push!(dtps, copydataplot)
    global pasteplot!(root::Tree{DataPlot}) = push!(root.children, Tree(copydataplot))
end

function showdtpks(dtps::Vector{DataPlot}, id, datastr, datafloat=Dict())
    for (i, dtp) in enumerate(dtps)
        if dtp.showdtpk
            datakeys = [sort(collect(keys(isempty(datastr) ? datafloat : datastr))); ""]
            datakeys == dtp.dtpk.datalist || (dtp.dtpk.datalist = datakeys)
            @c edit(dtp.dtpk, stcstr(id, "-", i), &dtp.showdtpk)
            syncplotdata(dtp.plot, dtp.dtpk, datastr, datafloat)
        end
    end
end

"绘图截图 → AI 附件队列并预填问题(Ask AI about this plot;figure 存于 QPlot.FIGURES)"
#截图读回:不能走 Makie.colorbuffer(screen) 完整路径——它内部 pollevents 会重入 GLFW
#全局事件轮询(污染 ImGui 主循环状态,导致后续渲染异常),还有多余的重复渲染与 SwapBuffers。
#这里只做安全的最小读回:切 GL 上下文 → 直接从 framebuffer 的 color 纹理读像素;
#figure 由 ImGui 扩展每帧 render_frame,内容始终是最新一帧。
function plotscreencapture(screen)
    GLMakie.GLAbstraction.gl_switch_context!(screen.glscreen)
    ctex = screen.framebuffer.buffers[:color]
    w, h = size(ctex)
    if size(ctex) != size(screen.framecache)
        screen.framecache = Matrix{GLMakie.RGB{GLMakie.N0f8}}(undef, size(ctex))
    end
    GLMakie.fast_color_data!(screen.framecache, ctex)
    img = screen.framecache
    return PermutedDimsArray(view(img, :, size(img, 2):-1:1), (2, 1))   #GL 原点在左下,翻 Y
end

function aiaskplot(name::AbstractString, fid::AbstractString)
    haskey(FIGURES, String(fid)) || return false
    fig = FIGURES[String(fid)]
    ext = Base.get_extension(CImGui, :MakieIntegration)
    isnothing(ext) && return false
    #找到该 Figure 挂载的 ImGui 集成 screen(渲染循环每帧 render_frame 它,内容最新)
    imfig = nothing
    for (_, m) in ext.makie_context
        m.figure === fig && (imfig = m; break)
    end
    imfig === nothing && return false   #绘图窗口尚未渲染过
    path = tempname() * ".png"
    try
        FileIO.save(path, plotscreencapture(imfig.screen))
        enc = QInsControlAI.ai_encodefile(path)
        enc === nothing && return false
        push!(QInsControlAI.AIATTACH[], (enc[1], enc[2], "plot-" * String(name) * ".png"))
        QInsControlAI.AIINJECT[] = "我截取了当前绘图 \"" * String(name) *
            "\" 的截图。请帮我检查它是否正常（坐标轴、数据分布、配色、布局等），如有问题给出对绘图配置的具体修改建议。"
        return true
    catch e
        @warn "[AI] plot screenshot failed" plot = String(name) exception = e
        return false
    finally
        rm(path; force = true)
    end
end

# ============ 多边形区域选区 → AI 生成区域扫描任务与绘图 ============
# 纯数据层原则(规避 DataInspector/pick 的 GL 状态污染):点击在 ImGui 侧捕获,数据坐标经
# Makie.mouseposition(纯 CPU 矩阵逆变换)获取;多子图消歧用 ax.scene.viewport[] 包含判定
# (pixelarea 在本 Makie 版本已废弃移除,hovered_scene 是未实现存根);overlay 画在 ImGui
# 前景绘制列表——点击时同步记录数据坐标与屏幕像素,选区期间相机交互已禁用,映射冻结零换算,
# 完全不往 GLMakie scene 里动态加 plot(嵌入式渲染路径不保证新 plot 的上传)。

const PLOTSEL = Dict{String,Dict{Symbol,Any}}()   #fid → 选区状态(on/axs/verts/spx/lastax/name)

selaxes(fig) = filter(x -> x isa Makie.Axis, fig.content)   #仅 2D 坐标轴(Axis3/LScene 类型不同天然排除)

function selstart!(fid::String, name::AbstractString, dtp)
    haskey(FIGURES, fid) || return false
    fig = FIGURES[fid]
    axs = selaxes(fig)
    isempty(axs) && return false   #无 2D 坐标轴:菜单置灰,不进入
    selstop!(fid)                  #重复进入先清旧状态
    sel = Dict{Symbol,Any}(
        :on => Ref(true), :axs => axs, :name => String(name),
        :verts => Makie.Point2f[],        #数据坐标(喂 AI)
        :spx => Tuple{Float32,Float32}[], #点击时的 ImGui 屏幕像素(画 overlay 用)
        :vax => Any[],                    #每顶点所属 Axis(拖拽时按顶点换算数据坐标)
        :closed => Ref(false), :dragidx => Ref(-1),
        :selidx => Ref(0),                #选中的顶点(0=无):Delete 键删除与右键菜单删除都作用在它上
        :lastax => nothing,
    )
    for ax in axs
        try   #禁用相机交互防拖拽冲突;API 不可用则降级(单击加点与拖拽平移可共存)
            Makie.deactivate_interaction!(ax, :dragpan)
            Makie.deactivate_interaction!(ax, :scrollzoom)
            Makie.deactivate_interaction!(ax, :rectanglezoom)
        catch
        end
    end
    #冻结实时刷新:新数据会移动 finallimits(视图缩放),overlay 与顶点的屏幕位置漂移,
    #相机的每帧禁用也会被 figure 重建抵消;退出选区时恢复
    sel[:dtp] = dtp
    sel[:rt_saved] = Bool[s.isrealtime for s in dtp.dtpk.series]
    for dtss in dtp.dtpk.series
        dtss.isrealtime = false
    end
    PLOTSEL[fid] = sel
    return true
end

function selstop!(fid::String)
    sel = get(PLOTSEL, fid, nothing)
    sel === nothing && return
    haskey(sel, :dtp) && for (i, dtss) in enumerate(sel[:dtp].dtpk.series)
        i <= length(sel[:rt_saved]) && (dtss.isrealtime = sel[:rt_saved][i])
    end
    for ax in sel[:axs]
        try   #恢复选区期间禁用的相机交互
            Makie.activate_interaction!(ax, :dragpan)
            Makie.activate_interaction!(ax, :scrollzoom)
            Makie.activate_interaction!(ax, :rectanglezoom)
        catch
        end
    end
    delete!(PLOTSEL, fid)
    return
end

"目标 Axis 判定(纯 Makie 侧,无 ImGui 坐标换算):对每个 2D Axis 求 mouseposition
(DataInspector 同款管线,已实证),落点在其 finallimits 内者即为目标。
ImGui 侧的 origin/rect/pixelarea 换算全部弃用——坐标系不统一是连续几个版本的坑。"
function selaxisat(axs)
    for a in axs
        pt = Makie.mouseposition(a.scene)
        lim = a.finallimits[]
        o, w = Makie.minimum(lim), Makie.widths(lim)
        (o[1] <= pt[1] <= o[1] + w[1] && o[2] <= pt[2] <= o[2] + w[2]) && return (a, pt)
    end
    return nothing
end

"新增顶点:数据坐标来自 selaxisat;屏幕像素即点击位置(选区期间相机交互已禁用,
数据↔屏幕映射冻结,overlay 直接画在点击处,零换算)。"
function seladd!(fid::String, fig)
    sel = get(PLOTSEL, fid, nothing)
    (sel === nothing || !sel[:on][]) && return
    hit = selaxisat(sel[:axs])
    hit === nothing && return
    ax, pt = hit
    mouse = CImGui.GetMousePos()
    push!(sel[:verts], Makie.Point2f(pt[1], pt[2]))
    push!(sel[:spx], (Float32(mouse.x), Float32(mouse.y)))
    push!(sel[:vax], ax)
    sel[:lastax] = ax
    sel[:closed][] = false                               #改动顶点序列后回到未闭合
    return
end

"拖拽已存在顶点:按住已有顶点移动时逐帧更新其数据坐标与屏幕像素"
function seldrag!(fid::String, fig)
    sel = get(PLOTSEL, fid, nothing)
    (sel === nothing || !sel[:on][]) && return
    idx = sel[:dragidx][]
    1 <= idx <= length(sel[:verts]) || return
    ax = sel[:vax][idx]
    ax === nothing && return
    pt = Makie.mouseposition(ax.scene)
    sel[:verts][idx] = Makie.Point2f(pt[1], pt[2])
    mouse = CImGui.GetMousePos()
    sel[:spx][idx] = (Float32(mouse.x), Float32(mouse.y))
    return
end

"命中已存在顶点(9px 容差):返回 1 基索引或 0"
function selhitvert(sel)
    mouse = CImGui.GetMousePos()
    for (i, p) in enumerate(sel[:spx])
        dx = mouse.x - p[1]; dy = mouse.y - p[2]
        dx * dx + dy * dy <= 81 && return i
    end
    return 0
end

function selundo!(fid::String)
    sel = get(PLOTSEL, fid, nothing)
    (sel === nothing || !sel[:on][]) && return
    isempty(sel[:verts]) || (pop!(sel[:verts]); pop!(sel[:spx]); pop!(sel[:vax]))
    sel[:closed][] = false
    sel[:selidx][] = 0
    return
end

function selclear!(fid::String)
    sel = get(PLOTSEL, fid, nothing)
    (sel === nothing || !sel[:on][]) && return
    empty!(sel[:verts]); empty!(sel[:spx]); empty!(sel[:vax])
    sel[:closed][] = false
    sel[:selidx][] = 0
    return
end

"删除任意顶点(单击选中后 Delete 键/右键菜单删除,索引即选中项);同时复位拖拽与选中状态"
function seldeletevert!(fid::String, idx::Int)
    sel = get(PLOTSEL, fid, nothing)
    (sel === nothing || !sel[:on][]) && return
    (1 <= idx <= length(sel[:verts])) || return
    deleteat!(sel[:verts], idx)
    deleteat!(sel[:spx], idx)
    deleteat!(sel[:vax], idx)
    sel[:closed][] = false
    sel[:dragidx][] = -1
    sel[:selidx][] = 0
    return
end

"闭合多边形:顶点(数据坐标)+ 目标 Axis 信息组装 JSON,经 AIINJECT 预填进聊天输入框"
function selfinish!(fid::String)
    sel = get(PLOTSEL, fid, nothing)
    (sel === nothing || !sel[:on][]) && return
    ax = get(sel, :lastax, nothing)
    ax === nothing && return
    length(sel[:verts]) < 3 && (@warn "[AI] region needs at least 3 vertices"; return)
    #区域必须落在同一子图(跨子图的顶点无法构成一个扫描区域)
    allof = length(unique(map(objectid, sel[:vax]))) == 1
    allof || (@warn "[AI] region vertices span multiple sub-plots - finish on one sub-plot"; return)
    verts = [(round(p[1]; sigdigits = 8), round(p[2]; sigdigits = 8)) for p in sel[:verts]]
    xs = first.(verts); ys = last.(verts)
    bbox = [round(minimum(xs); sigdigits = 8), round(minimum(ys); sigdigits = 8),
            round(maximum(xs); sigdigits = 8), round(maximum(ys); sigdigits = 8)]
    steps = [max(5, round(Int, (bbox[3] - bbox[1]) / 20)), max(5, round(Int, (bbox[4] - bbox[2]) / 20))]
    payload = Dict(
        "kind" => "region_scan", "plot" => sel[:name],
        "xlabel" => ax.xlabel[], "ylabel" => ax.ylabel[],
        "vertices" => verts, "bbox" => bbox, "suggested_steps" => steps,
    )
    QInsControlAI.AIINJECT[] = string(
        "我在绘图 \"", sel[:name], "\" 上框选了一个多边形区域(JSON 如下)。请按提示词的区域扫描惯用法:",
        "① 生成只扫该区域的任务脚本(边界框两段式 sweep + if/else 跳点 + @saveblock NaN 占位,注意 @saveblock 键与读数键逐字一致);",
        "② 生成对应的热图绘图配置(区域外 NaN 自动空白 + 多边形描边)。两个产物都直接用 create_task / create_plot 交付。\n",
        JSON.json(payload))
    selstop!(fid)
    return
end

function renderplots(dtps::Vector{DataPlot}, id)
    for (i, dtp) in enumerate(dtps)
        dtp.showplot || (haskey(PLOTSEL, stcstr(id, "-", i)) && selstop!(stcstr(id, "-", i)); continue)
        ws = (
            dtp.plot.size[1] + 2unsafe_load(IMGUISTYLE.WindowPadding.x),
            dtp.plot.size[2] + 2unsafe_load(IMGUISTYLE.WindowPadding.y) + CImGui.GetFrameHeight()
        )
        CImGui.SetNextWindowSize(ws, CImGui.ImGuiCond_Once)
        fid = stcstr(id, "-", i)
        sel = get(PLOTSEL, fid, nothing)
        #选区状态进标题(不占布局、不遮挡绘图):[选区 N 点·已闭合]
        selactive = sel !== nothing && sel[:on][]
        nm = stcstr(
            MORESTYLE.Icons.Plot, " ", mlstr("Plot"), " ", i, " ", dtp.name,
            selactive ? stcstr(" [", mlstr("region selection"), ": ", length(sel[:verts]),
                mlstr(" pts"), sel[:closed][] ? "·" * mlstr("closed") : "", "]") : "",
            "###", id, "-", i, "dtv"
        )
        begun, own, popenarg = @c BeginNoClose(nm, &dtp.showplot, true; hastitle=true)
        if begun
            SetWindowShadow()
            QPlot(dtp.plot, fid)
            if selactive
                #实时刷新会重建 figure 并把交互恢复默认——每帧重新禁用,否则拖拽顶点时
                #相机的拖拽/滚轮缩放会同时生效(用户实测的冲突来源)
                for ax in sel[:axs]
                    try
                        Makie.deactivate_interaction!(ax, :dragpan)
                        Makie.deactivate_interaction!(ax, :scrollzoom)
                        Makie.deactivate_interaction!(ax, :rectanglezoom)
                    catch
                    end
                end
                #门控:本窗口须为焦点(点击其他窗口/窗口外不误加点);弹窗打开时不响应。
                #目标 Axis 与数据坐标完全由 Makie 侧判定(selaxisat),ImGui 坐标不参与
                gate = CImGui.IsWindowFocused(CImGui.ImGuiFocusedFlags_RootAndChildWindows) &&
                       !CImGui.IsPopupOpen(C_NULL, CImGui.ImGuiPopupFlags_AnyPopupId)
                #左键:命中已有点 → 选中并进入拖拽;点空白 → 加新点并清选中
                if gate && CImGui.IsMouseClicked(0)
                    hit = selhitvert(sel)
                    sel[:selidx][] = hit
                    sel[:dragidx][] = hit
                    hit == 0 && haskey(FIGURES, fid) && seladd!(fid, FIGURES[fid])
                end
                gate && sel[:dragidx][] > 0 && CImGui.IsMouseDown(0) &&
                    haskey(FIGURES, fid) && seldrag!(fid, FIGURES[fid])
                #右键点到顶点上:直接选中它(随后弹出的窗口菜单就停在该点旁,可直接删)
                gate && CImGui.IsMouseReleased(1) && (sel[:selidx][] = selhitvert(sel); nothing)
                #Delete 键删除选中点
                gate && sel[:selidx][] > 0 && CImGui.IsKeyPressed(CImGui.ImGuiKey_Delete) &&
                    seldeletevert!(fid, sel[:selidx][])
                !CImGui.IsMouseDown(0) && (sel[:dragidx][] = -1)
            end
            #右键绘图窗口 → 区域选区 / 截图发给 AI(视觉模型)
            if CImGui.BeginPopupContextItem()
                if sel === nothing || !sel[:on][]
                    axs = haskey(FIGURES, fid) ? selaxes(FIGURES[fid]) : Makie.Axis[]
                    isempty(axs) && CImGui.TextDisabled(mlstr("no 2D axis in this plot"))
                    CImGui.MenuItem(
                        stcstr(MORESTYLE.Icons.SelectPath, " ", mlstr("Polygon region for AI scan")), C_NULL, false, !isempty(axs)
                    ) && selstart!(fid, dtp.name, dtp)
                else
                    CImGui.MenuItem(mlstr("Undo last vertex"), C_NULL, false, true) && selundo!(fid)
                    CImGui.MenuItem(mlstr("Clear vertices"), C_NULL, false, true) && selclear!(fid)
                    CImGui.MenuItem(
                        mlstr("Close polygon (connect first & last)"), C_NULL, false,
                        length(sel[:verts]) >= 3 && !sel[:closed][]
                    ) && (sel[:closed][] = true)
                    #删除选中的顶点:先单击选中,再右键(菜单就停在该点旁)或按 Delete
                    sel[:selidx][] > 0 && sel[:selidx][] <= length(sel[:verts]) &&
                        CImGui.MenuItem(
                            stcstr(mlstr("Delete selected vertex"), " ", sel[:selidx][]),
                            C_NULL, false, true
                        ) && seldeletevert!(fid, sel[:selidx][])
                    CImGui.MenuItem(mlstr("Finish and ask AI to generate"), C_NULL, false, true) && selfinish!(fid)
                    CImGui.MenuItem(mlstr("Exit region selection"), C_NULL, false, true) && selstop!(fid)
                end
                CImGui.Separator()
                CImGui.MenuItem(stcstr(MORESTYLE.Icons.AIAssistant, " ", mlstr("Ask AI about this plot"))) &&
                    aiaskplot(dtp.name, fid)
                CImGui.EndPopup()
            end
            #顶点 overlay:ImGui 前景绘制列表(相机交互已禁用,屏幕位置在点击时冻结);
            #已闭合时补画首尾连接边;拖拽中的顶点高亮
            if selactive
                fdl = CImGui.GetForegroundDrawList()
                sps = sel[:spx]
                col = CImGui.GetColorU32(CImGui.ImGuiCol_Text)
                #StrokeLegacy:1.93 起 AddLine 不再带 0.5px 偏移,补上以保持线段清晰(见 Extensions.jl)
                for j in 2:length(sps)
                    CImGui.AddLine(fdl, sps[j-1], sps[j], col, 2, ImDrawFlags_StrokeLegacy)
                end
                sel[:closed][] && length(sps) >= 3 && CImGui.AddLine(fdl, sps[end], sps[1], col, 2, ImDrawFlags_StrokeLegacy)
                selcol = CImGui.ColorConvertFloat4ToU32(CImGui.ImVec4(MORESTYLE.Colors.WarnText...))
                for (j, p) in enumerate(sps)
                    CImGui.AddCircleFilled(fdl, p, 5, col)
                    picked = sel[:selidx][] == j
                    CImGui.AddCircle(
                        fdl, p, picked ? 11 : (sel[:dragidx][] == j ? 12 : 8),
                        picked ? selcol : col
                    )
                end
            end
        end
        @c EndNoClose(own, &dtp.showplot, popenarg)
    end
end

function update!(dtps::Vector{DataPlot}, datastr, datafloat=Dict(); all=false)
    for dtp in dtps
        (all || dtp.showplot) || continue
        dtp.dtpk.update = true
        syncplotdata(dtp.plot, dtp.dtpk, datastr, datafloat)
    end
end

norealtime!(root::Tree{DataPlot}) = norealtime!(plotleaves(root))
function norealtime!(dtps::Vector{DataPlot})
    for dtp in dtps
        for dtss in dtp.dtpk.series
            dtss.isrealtime = false
        end
    end
    return dtps
end

rmplots!(root::Tree{DataPlot}) = rmplots!(plotleaves(root))
function rmplots!(dtps::Vector{DataPlot})
    for dtp in dtps
        rmplot!(dtp.plot)
    end
end