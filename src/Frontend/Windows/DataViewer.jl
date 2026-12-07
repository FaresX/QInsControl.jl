@kwdef mutable struct DataViewer
    dtps::Vector{DataPlot} = []
    data::Dict = Dict()
    p_open::Bool = true
end

let
    filteron::Bool = false
    filterins::String = ""
    filteraddr::String = ""
    filterqt::String = ""
    global function edit(dtviewer::DataViewer, path, id)
        CImGui.BeginChild("DataViewer")
        if CImGui.BeginTabBar("Data Viewer")
            if CImGui.BeginTabItem(mlstr("Instrument Status"))
                if true in occursin.(r"instrbufferviewers/.*", keys(dtviewer.data))
                    if CImGui.BeginPopupContextItem()
                        CImGui.Text(mlstr("Display Columns"))
                        @c CImGui.SliderInt("##InsBuf col num", &CONF.InsBuf.showcol, 1, 6)
                        CImGui.EndPopup()
                    end
                    insbufkeys::Vector{String} = sort(
                        [key for key in keys(dtviewer.data) if occursin(r"instrbufferviewers/.*", key)]
                    )
                    BoxTextColored(mlstr("Filter"))
                    CImGui.SameLine()
                    @c CImGui.Checkbox("##Filter", &filteron)
                    if filteron
                        w = (CImGui.GetContentRegionAvail().x - 3unsafe_load(IMGUISTYLE.ItemInnerSpacing.x)) / 4
                        CImGui.SameLine()
                        ibvs1 = dtviewer.data[insbufkeys[1]]
                        inses = Dict{String,Vector{String}}()
                        for (ins, instrs) in ibvs1
                            isempty(instrs) || (inses[ins] = collect(keys(instrs)))
                        end
                        CImGui.PushItemWidth(w)
                        @c ComboS("##Instruments", &filterins, keys(inses))
                        CImGui.SameLine()
                        @c ComboS("##Addresses", &filteraddr, haskey(inses, filterins) ? [inses[filterins]; ""] : [""])
                        CImGui.SameLine()
                        aliases = haskey(INSTRCONF, filterins) ? [[qt.alias for qt in values(INSTRCONF[filterins].quantities)]; ""] : [""]
                        @c ComboS("##Quantities", &filterqt, aliases)
                        CImGui.PopItemWidth()
                    end
                    CImGui.BeginChild("instrument status")
                    for insbuf in insbufkeys
                        logtime::String = split(insbuf, "/")[2]
                        CImGui.PushStyleColor(CImGui.ImGuiCol_Text, MORESTYLE.Colors.WarnText)
                        CImGui.Button(logtime, (-0.1, 0.0))
                        CImGui.PopStyleColor()
                        CImGui.PushID(logtime)
                        view(
                            dtviewer.data[insbuf];
                            filterins=filterins, filteraddr=filteraddr, filterqt=filterqt, filteron=filteron
                        )
                        CImGui.PopID()
                    end
                    CImGui.EndChild()
                else
                    CImGui.Text(mlstr("data not loaded or data format not supported!"))
                end
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Actions"))
                if CImGui.BeginPopupContextItem()
                    CImGui.Text(mlstr("Display Columns"))
                    @c CImGui.SliderInt("##InsBuf col num", &CONF.InsBuf.showcol, 1, 6)
                    CImGui.EndPopup()
                end
                haskey(dtviewer.data, "actions") ? viewactions(dtviewer.data["actions"]) : CImGui.Text(mlstr("No actions!"))
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Script"))
                if haskey(dtviewer.data, "daqtask")
                    CImGui.PushID(id)
                    view(dtviewer.data["daqtask"])
                    CImGui.PopID()
                else
                    CImGui.Text(mlstr("data not loaded or data format not supported!"))
                end
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Circuit"))
                if haskey(dtviewer.data, "circuit")
                    CImGui.PushID(id)
                    view(dtviewer.data["circuit"], stcstr("DataViewerCircuit", id))
                    CImGui.PopID()
                else
                    CImGui.Text(mlstr("data not loaded or data format not supported!"))
                end
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Data"))
                if haskey(dtviewer.data, "data")
                    if CImGui.BeginPopupContextItem()
                        if CImGui.MenuItem(stcstr(MORESTYLE.Icons.DataFormatter, " ", mlstr("Export")))
                            exportdata(dtviewer.data["data"])
                        end
                        CImGui.EndPopup()
                    end
                    showdata(dtviewer.data["data"], id)
                else
                    CImGui.Text(mlstr("data not loaded or data format not supported!"))
                end
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Plots"))
                if haskey(dtviewer.data, "data")
                    CImGui.BeginChild("DataPlots")
                    if CImGui.Button(stcstr(MORESTYLE.Icons.NewFile, " ", mlstr("New Plot")), (Cfloat(-1), 2CImGui.GetFontSize()))
                        push!(dtviewer.dtps, DataPlot())
                    end
                    edit(dtviewer.dtps, dtviewer.data["data"])
                    CImGui.EndChild()
                    if CImGui.BeginPopup("add plot")
                        CImGui.MenuItem(stcstr(MORESTYLE.Icons.NewFile, " ", mlstr("New Plot"))) && push!(dtviewer.dtps, DataPlot())
                        CImGui.MenuItem(stcstr(MORESTYLE.Icons.Paste, " ", mlstr("Paste Plot"))) && pasteplot!(dtviewer.dtps)
                        CImGui.EndPopup()
                    end
                    if !CImGui.IsAnyItemHovered() && CImGui.IsWindowHovered(CImGui.ImGuiHoveredFlags_ChildWindows)
                        CImGui.IsMouseClicked(1) && CImGui.OpenPopup("add plot")
                    end
                else
                    CImGui.Text(mlstr("data not loaded or data format not supported!"))
                end
                CImGui.EndTabItem()
            end
            CImGui.PushStyleColor(
                CImGui.ImGuiCol_Tab,
                if haskey(dtviewer.data, "revision")
                    MORESTYLE.Colors.HighlightText
                else
                    CImGui.c_get(IMGUISTYLE.Colors, CImGui.ImGuiCol_Tab)
                end
            )
            if CImGui.BeginTabItem(mlstr("Revision"))
                if haskey(dtviewer.data, "daqtask") || haskey(dtviewer.data, "circuit")
                    if haskey(dtviewer.data, "revision")
                        CImGui.TextColored(MORESTYLE.Colors.HighlightText, mlstr("Description"))
                        desp = dtviewer.data["revision"]["description"]
                        y = (1 + length(findall("\n", desp))) * CImGui.GetTextLineHeight() +
                            2unsafe_load(IMGUISTYLE.FramePadding.y)
                        @c InputTextMultilineRSZ("##Description", &desp, (Cfloat(-1), y))
                        dtviewer.data["revision"]["description"] = desp
                        edit(dtviewer.data["revision"]["circuit"], stcstr("DataViewerRevision", id))
                    else
                        if CImGui.Button(stcstr(MORESTYLE.Icons.NewFile, "##new revision"), (-1, -1))
                            dtviewer.data["revision"] = Dict(
                                "description" => "",
                                "circuit" => deepcopy(dtviewer.data["circuit"])
                            )
                            loadsamplebasenode!(dtviewer.data["revision"]["circuit"])
                        end
                    end
                else
                    CImGui.Text(mlstr("data not loaded or data format not supported!"))
                end
                CImGui.EndTabItem()
            end
            CImGui.PopStyleColor()
            if CImGui.BeginTabItem(mlstr("Information"))
                if haskey(dtviewer.data, "info")
                    # 旧 Julia 版本写入的 info(OrderedDict)在新版本下经 JLD2 重建为
                    # ReconstructedMutable(内部字段布局已变)无法迭代;info 仅用于
                    # 版本展示,不可迭代时跳过
                    info = dtviewer.data["info"]
                    if info isa AbstractDict
                        for (key, info) in info
                            SeparatorTextColored(MORESTYLE.Colors.HighlightText, key)
                            CImGui.Text(string(info))
                        end
                    else
                        CImGui.Text(mlstr("no available information!"))
                    end
                else
                    CImGui.Text(mlstr("no available information!"))
                end
                CImGui.EndTabItem()
            end
            if igTabItemButton(stcstr(MORESTYLE.Icons.SaveButton, " ", mlstr("Save")), 0)
                @trycatch mlstr("error saving data!!!") begin #保存失败不能打断渲染帧,否则 ImGui Begin/End 栈失衡
                    if isfile(path)
                        saveqdt(dtviewer, path)
                    else
                        savepath = save_file(; filterlist="qdt")
                        savepath == "" || saveqdt(dtviewer, savepath)
                    end
                end
            end
            CImGui.SameLine()
            haskey(dtviewer.data, "valid") || push!(dtviewer.data, "valid" => false)
            valid = dtviewer.data["valid"]
            @c(CImGui.Checkbox(mlstr("Valid"), &valid)) && (dtviewer.data["valid"] = valid)
            CImGui.EndTabBar()
        end
        CImGui.EndChild()
        haskey(dtviewer.data, "data") && showdtpks(dtviewer.dtps, stcstr("DataViewer", id), dtviewer.data["data"])
    end
end

#数值转文本:旧版 Julia(1.10)给 Float16/Float32 加类型后缀("1.5f0"),转出的文本无法再解析;
#先升到 Float64 再转,保证在各版本 Julia 下都是干净的数字文本(1.13 实测本就干净,此处为跨版本防御)
valtostr(x::Float16) = string(Float64(x))
valtostr(x) = string(x)

#矩阵列(多字段读数)按驱动声明的分隔符拼回一行文本,查不到驱动时用逗号
_colsep(key) = (sep = qtstorage(key)[2]; sep == "" ? "," : sep)
_coltext(key, val::AbstractMatrix{<:Real}) =
    String[join((valtostr(val[k, i]) for k in 1:size(val, 1)), _colsep(key)) for i in 1:size(val, 2)]
_coltext(key, val) = String[valtostr(x) for x in val]

"文件里的数据列转成字符串列(表格、绘图、导出只认字符串)。`errs` 是落盘时另存的失败读数原文
(列名 => 位置 => 原文),在对应位置还原,所以看到的就是仪器当初返回的文本"
function stringifycols(cols::AbstractDict, errs=nothing)
    data = cols isa Dict{String,Vector{String}} ? cols :
           Dict{String,Vector{String}}(String(key) => _coltext(key, val) for (key, val) in cols)
    if errs isa AbstractDict
        for (key, pos) in errs
            col = get(data, key, nothing)
            col isa Vector{String} || continue
            for (i, raw) in pos
                idx = Int(i)
                1 <= idx <= length(col) || continue
                col[idx] = String(raw)
            end
        end
    end
    return data
end

"就地归一化整个文件字典:data 各列转为字符串列并还原失败读数原文;errdata 随后移除,再保存时按需重建"
function normalizefiledata!(filedict::AbstractDict)
    haskey(filedict, "data") || return filedict
    filedict["data"] = stringifycols(filedict["data"], get(filedict, "errdata", nothing))
    pop!(filedict, "errdata", nothing)
    return filedict
end

"只读出文件的 data 并还原失败读数原文,得到字符串列:供不经过查看器的导出与合并使用。
宏调用必须带括号:裸的 `@trypasse load(...) Dict(), ...` 会把后面的逗号参数一并吞掉"
loadstringified(path) = stringifycols(
    @trypasse(load(path, "data"), Dict()),
    @trypass(load(path, "errdata"), nothing)
)

function loaddtviewer!(dtviewer::DataViewer, path, id)
    data = if split(basename(path), '.')[end] in ["qdt", "daq", "cfg"]
        dataload = @trypasse load(path) nothing
        if isnothing(dataload)
            datadict = Dict()
            for key in ["actions", "daqtask", "circuit", "data", "revision", "info", "valid"]
                loadval = @trypass load(path, key) nothing
                isnothing(loadval) || push!(datadict, key => loadval)
            end
            datadict
        else
            dataload
        end
    else
        Dict()
    end
    loaddtviewer!(dtviewer, data, id)
end
function loaddtviewer!(dtviewer::DataViewer, data::Dict, id)
    dtviewer.data = data
    normalizefiledata!(dtviewer.data)
    if haskey(dtviewer.data, "daqdataplots")
        dtviewer.dtps = dtviewer.data["daqdataplots"]
        for (i, dtp) in enumerate(dtviewer.dtps)
            dtp.plot.id = stcstr(id, "-", i)
        end
        haskey(dtviewer.data, "data") && update!(dtviewer.dtps, dtviewer.data["data"])
    end
    if !isempty(dtviewer.data)
        haskey(dtviewer.data, "circuit") && loadsamplebasenode!(dtviewer.data["circuit"])
        if haskey(dtviewer.data, "revision")
            for (_, node) in dtviewer.data["revision"]["circuit"].nodes
                if node isa SampleHolderNode
                    @trycatch mlstr("loading image failed!!!") begin
                        img = RGBA.(jpeg_decode(node.imgr.image))
                        imgsize = size(img)
                        tex_ref = CImGui.create_image_texture(imgsize...)
                        node.imgr.id = tex_ref._TexID
                        CImGui.update_image_texture(tex_ref, img, imgsize...)
                    end
                end
            end
        end
    end
end
function loadsamplebasenode!(circuit::NodeEditor)
    for (_, node) in circuit.nodes
        if node isa SampleHolderNode
            @trycatch mlstr("loading image failed!!!") begin
                img = RGBA.(jpeg_decode(node.imgr.image))
                imgsize = size(img)
                tex_ref = CImGui.create_image_texture(imgsize...)
                node.imgr.id = tex_ref._TexID
                CImGui.update_image_texture(tex_ref, img, imgsize...)
            end
        end
    end
end

atclosedtviewer!(dtviewer::DataViewer) = (rmtextures!(dtviewer); rmplots!(dtviewer))
function rmtextures!(dtv::DataViewer)
    if haskey(dtv.data, "circuit")
        for (_, node) in dtv.data["circuit"].nodes
            node isa SampleHolderNode && destroytexture!(imtexid(node.imgr.id))
        end
    end
    if haskey(dtv.data, "revision")
        for (_, node) in dtv.data["revision"]["circuit"].nodes
            node isa SampleHolderNode && destroytexture!(imtexid(node.imgr.id))
        end
    end
end
rmplots!(dtv::DataViewer) = rmplots!(dtv.dtps)

function saveqdt(dtviewer::DataViewer, path)
    if !isempty(dtviewer.data)
        jldopen(path, "w") do file
            file["formatversion"] = QDTFMTVERSION
            for key in keys(dtviewer.data)
                key == "info" && continue
                key == "formatversion" && continue #加载时整表读入的版本号,开头已统一写入,重复写会抛 already present
                key == "errdata" && continue #失败读数原文随 data 一并重新生成,不沿用文件里的旧值
                key == "daqdataplots" && (file[key] = deepcopy(dtviewer.dtps); continue)
                if key == "data"
                    data, errdata = convertdatabuf(dtviewer.data["data"])
                    file["data"] = data
                    isempty(errdata) || (file["errdata"] = errdata)
                    continue
                end
                file[key] = dtviewer.data[key]
            end
            file["info"] = FILEINFO
        end
    end
end

let
    flags::Cint = 0
    flags |= CImGui.ImGuiTableFlags_ScrollY
    flags |= CImGui.ImGuiTableFlags_Resizable
    flags |= CImGui.ImGuiTableFlags_Reorderable
    # flags |= CImGui.ImGuiTableFlags_Sortable
    flags |= CImGui.ImGuiTableFlags_Hideable
    flags |= CImGui.ImGuiTableFlags_BordersOuter
    flags |= CImGui.ImGuiTableFlags_BordersInnerV
    flags |= CImGui.ImGuiTableFlags_RowBg
    pagei::Dict = Dict()
    global function showdata(data, id)
        lmax = max_with_empty(length.(values(data)))
        haskey(pagei, id) || (pagei[id] = 1)
        pages = ceil(Int, lmax / CONF.DtViewer.showdatarow)
        pagei[id] > pages && (pagei[id] = 1)
        showpagewidth = CImGui.CalcTextSize(stcstr(" ", pagei[id], " / ", pages, " ")).x
        contentwidth = CImGui.GetContentRegionAvail().x
        CImGui.PushID(id)
        if CImGui.Button(ICONS.ICON_CARET_LEFT, ((contentwidth - showpagewidth) / 2, Cfloat(0)))
            pagei[id] > 1 && (pagei[id] -= 1)
        end
        CImGui.SameLine()
        CImGui.Text(stcstr(" ", pagei[id], " / ", pages, " "))
        CImGui.IsItemHovered() && CImGui.IsMouseDoubleClicked(0) && CImGui.OpenPopup(stcstr("selectpage", id))
        if CImGui.BeginPopup(stcstr("selectpage", id))
            pagei_buf::Cint = pagei[id]
            @c CImGui.DragInt(
                stcstr("##selectpage", id),
                &pagei_buf,
                1, 1, lmax, "%d",
                CImGui.ImGuiSliderFlags_AlwaysClamp
            )
            pagei[id] = pagei_buf
            CImGui.EndPopup()
        end
        CImGui.SameLine()
        if CImGui.Button(ICONS.ICON_CARET_RIGHT, ((contentwidth - showpagewidth) / 2, Cfloat(0)))
            pagei[id] < pages && (pagei[id] += 1)
        end
        CImGui.BeginChild("showdatatable")
        if CImGui.BeginTable("showdata", length(data) + 1, flags)
            CImGui.TableSetupScrollFreeze(0, 1)
            CImGui.TableSetupColumn(mlstr("Rows"), CImGui.ImGuiTableColumnFlags_WidthFixed, 4CImGui.GetFontSize())
            for key in keys(data)
                CImGui.TableSetupColumn(key)
            end
            CImGui.TableHeadersRow()

            startpage = (pagei[id] - 1) * CONF.DtViewer.showdatarow + 1
            stoppage = pagei[id] * CONF.DtViewer.showdatarow
            for i in startpage:(pagei[id] == pages ? lmax : stoppage)
                CImGui.TableNextRow()
                CImGui.TableSetColumnIndex(0)
                CImGui.Text(stcstr(i))
                for (j, val) in enumerate(values(data))
                    CImGui.TableSetColumnIndex(j)
                    CImGui.Text(i > length(val) ? "" : val[i])
                end
            end
            CImGui.EndTable()
        end
        CImGui.EndChild()
        CImGui.PopID()
    end
end

function exportdata(data::Dict{String,Vector{String}})
    exportpath = save_file(; filterlist="csv")
    if exportpath != ""
        @trycatch mlstr("exporting data failed!!!") begin
            exportdata(exportpath, data, Val(Symbol(split(basename(exportpath), '.')[end])))
        end
    end
end

function exportdata(path::AbstractString, data::Dict{String,Vector{String}}, ::Val{:csv})
    maxl = max_with_empty(length.(values(data)))
    data_cols = length(data)
    buf = fill("", maxl + 1, data_cols)
    @views for (i, kv) in enumerate(data)
        buf[1, i] = kv.first
        buf[2:length(kv.second)+1, i] = kv.second
    end
    open(path, "w") do file
        for row in eachrow(buf)
            println(file, join(row, ','))
        end
    end
end

exportdata(path::AbstractString, data::Dict{String,Vector{String}}, _) = exportdata(path, data, Val(:csv))