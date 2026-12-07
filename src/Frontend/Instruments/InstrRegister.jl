let
    edithelp::Bool = false
    global function edit(qtcf::QuantityConf, instrnm)
        @c InputTextRSZ(mlstr("alias"), &qtcf.alias)
        @c CImGui.DragFloat(mlstr("write timeout"), &qtcf.timeoutw, 0.1, 0, 60, "%.3f", CImGui.ImGuiSliderFlags_AlwaysClamp)
        @c CImGui.DragFloat(mlstr("read timeout"), &qtcf.timeoutr, 0.1, 0, 60, "%.3f", CImGui.ImGuiSliderFlags_AlwaysClamp)
        @c ComboS(mlstr("unit type"), &qtcf.U, keys(CONF.U))
        @c InputTextRSZ(mlstr("command"), &qtcf.cmdheader)
        width = CImGui.GetItemRectSize().x / 2 - 2CImGui.CalcTextSize(" =>  ").x
        CImGui.SameLine()
        if CImGui.Button(mlstr("Drivers"))
            Threads.@spawn @trycatch mlstr("error editing driver!!!") begin
                driverfile = joinpath(ENV["QInsControlAssets"], "ExtraLoad/$instrnm.jl") |> abspath
                isfile(driverfile) || FileIO.open(() -> (), driverfile, "w")
                DefaultApplication.open(driverfile; wait=true)
                isempty(read(driverfile)) && Base.Filesystem.rm(driverfile; force=true)
            end
        end
        CImGui.SameLine()
        if CImGui.Button(MORESTYLE.Icons.InstrumentsManualRef)
            # for file in readdir(joinpath(ENV["QInsControlAssets"], "ExtraLoad"), join=true)
            #     try
            #         endswith(basename(file), ".jl") && timed_remotecall_wait(include, workers()[1], file; timeout=60)
            #     catch e
            #         @error "[$(now())]\n$(mlstr("reloading drivers failed"))" exception = e file = file
            #         showbacktrace()
            #     end
            # end
            timed_remotecall_wait(loadinsconf, workers()[1]; timeout=60)
        end
        # optkeys = join(qtcf.optkeys, "\n")
        # optvalues = join(qtcf.optvalues, "\n")
        # @c(InputTextRSZ("可选值", &optkeys)) && (qtcf.optkeys = split(optkeys, '\n'))
        # @c(InputTextRSZ("可选值", &optvalues)) && (qtcf.optvalues = split(optvalues, '\n'))

        if !isempty(qtcf.optkeys)
            CImGui.BeginGroup()
            for (i, key) in enumerate(qtcf.optkeys)
                CImGui.PushID(stcstr("optvalue", i))
                CImGui.PushItemWidth(width)
                if @c InputTextRSZ("##optkey", &key)
                    key == "" || (qtcf.optkeys[i] = key)
                end
                CImGui.PopItemWidth()
                CImGui.SameLine()
                CImGui.Text(" => ")
                CImGui.SameLine()
                CImGui.PushItemWidth(width)
                val = qtcf.optvalues[i]
                if @c InputTextRSZ("##optvalue", &val)
                    val == "" || (qtcf.optvalues[i] = val)
                end
                CImGui.PopItemWidth()
                CImGui.SameLine()
                if CImGui.Button(MORESTYLE.Icons.Delete)
                    deleteat!(qtcf.optkeys, i)
                    deleteat!(qtcf.optvalues, i)
                end
                CImGui.PopID()
            end
            CImGui.EndGroup()
            CImGui.SameLine()
        end
        CImGui.PushID("addopt")
        if CImGui.Button(MORESTYLE.Icons.NewFile)
            push!(qtcf.optkeys, string("key", length(qtcf.optkeys) + 1))
            push!(qtcf.optvalues, "")
        end
        CImGui.PopID()
        CImGui.SameLine()
        CImGui.Text(mlstr("optional values"))
        @c ComboS(mlstr("variable type"), &qtcf.type, ["sweep", "set", "read"])
        @c ComboS(mlstr("data type"), &qtcf.datatype, DATATYPENAMES)
        CImGui.PushItemWidth((CImGui.CalcItemWidth() - unsafe_load(IMGUISTYLE.ItemSpacing.x)) / 2)
        @c InputTextRSZ(mlstr("##separator"), &qtcf.separator, ImGuiInputTextFlags_AllowTabInput)
        CImGui.SameLine()
        qtcf.separator == "" && (qtcf.numread = 1)
        @c CImGui.DragInt(mlstr("separator"), &qtcf.numread, 1, 1, 36, "%d", CImGui.ImGuiSliderFlags_AlwaysClamp)
        CImGui.PopItemWidth()
        CImGui.TextColored(MORESTYLE.Colors.InfoText, mlstr("help document"))
        if edithelp
            lines = split(qtcf.help, '\n')
            x = CImGui.CalcTextSize(lines[argmax(lengthpr.(lines))]).x
            width = CImGui.GetContentRegionAvail().x
            x = x > width ? x : width
            y = (1 + length(findall("\n", qtcf.help))) * CImGui.GetTextLineHeight() + 2unsafe_load(IMGUISTYLE.FramePadding.y)
            CImGui.BeginChild("edit help", (Cfloat(0), y), false, CImGui.ImGuiWindowFlags_HorizontalScrollbar)
            @c InputTextMultilineRSZ("##help doc", &qtcf.help, (x, y))
            # !CImGui.IsItemHovered() && !CImGui.IsItemActive() && CImGui.IsMouseClicked(0) && (edithelp = false)
            CImGui.IsItemDeactivated() && (edithelp = false)
            CImGui.EndChild()
        else
            region = TextRect(
                replace(string(qtcf.help, "\n "), "\\\n" => "");
                nochild=true, size=(CImGui.GetContentRegionAvail().x, Cfloat(0))
            )
            CImGui.IsMouseDoubleClicked(0) && mousein(region...) && (edithelp = true)
        end
    end
end

let
    # firsttime::Bool = true
    selectedins::String = "VirtualInstr"
    selectedqt::String = ""
    deldialog::Bool = false
    isrename::Dict{String,Bool} = Dict()
    qtname::String = ""
    editqt::QuantityConf = QuantityConf()
    default_insbufs = Dict{String,InstrBuffer}()
    global function InstrRegister(p_open::Ref)
        CImGui.SetNextWindowSize((800, 600) .* CImGui.GetWindowDpiScale(), CImGui.ImGuiCond_Once)

        nm = stcstr(MORESTYLE.Icons.InstrumentsRegister, "  ", mlstr("Instrument Registration"), "###ins reg")
        begun, own, popenarg = BeginNoClose(nm, p_open)
        if begun
            SetWindowBgImage(
                CONF.BGImage.registration.path;
                rate=CONF.BGImage.registration.rate,
                use=CONF.BGImage.registration.use
            )
            CImGui.Columns(2, "InstrRegister", false)
            # firsttime && (CImGui.SetColumnOffset(1, CImGui.GetWindowWidth() * 0.25); firsttime = false)
            CImGui.SetColumnOffset(1, CImGui.GetWindowWidth() * 0.25)
            CImGui.PushStyleColor(CImGui.ImGuiCol_ChildBg, MORESTYLE.Colors.ToolBarBg)
            CImGui.BeginChild("Toolbar")
            CImGui.PopStyleColor()
            CImGui.BeginChild("Instruments", (Cfloat(0), -2CImGui.GetFrameHeight() - 2unsafe_load(IMGUISTYLE.ItemSpacing.y)))
            CImGui.PushStyleVar(CImGui.ImGuiStyleVar_SelectableTextAlign, (0.5, 0.5))
            for (oldinsnm, inscf) in INSTRCONF
                oldinsnm == "Others" && continue
                haskey(isrename, oldinsnm) || (isrename[oldinsnm] = false)
                renamei = isrename[oldinsnm]
                newinsnm = oldinsnm
                CImGui.PushItemWidth(-1)
                if @c RenameSelectable(
                    "##RenameInsConf", &renamei, &newinsnm, selectedins == oldinsnm,
                    0, (Cfloat(0), 3CImGui.GetFrameHeight() / 2);
                    size2=(Cfloat(-1), 3CImGui.GetFrameHeight() / 2),
                    fixedlabel=stcstr(inscf.conf.icon, " ")
                )
                    selectedins = oldinsnm
                    selectedqt = ""
                end
                CImGui.PopItemWidth()
                if !(newinsnm == "" || haskey(INSTRCONF, newinsnm))
                    if isrename[oldinsnm] && !renamei
                        setvalue!(INSTRCONF, oldinsnm, newinsnm => inscf)
                        timed_remotecall_wait(workers()[1], oldinsnm, newinsnm, inscf) do oldinsnm, newinsnm, inscf
                            setvalue!(INSTRCONF, oldinsnm, newinsnm => inscf)
                        end
                        INSTRBUFFERVIEWERS[newinsnm] = pop!(INSTRBUFFERVIEWERS, oldinsnm)
                        selectedins = newinsnm
                        isrename[newinsnm] = renamei
                    else
                        isrename[oldinsnm] = renamei
                    end
                else
                    isrename[oldinsnm] = renamei
                end
                if CImGui.BeginPopupContextItem()
                    CImGui.MenuItem(
                        stcstr(MORESTYLE.Icons.Delete, " ", mlstr("Delete"), "##INSTRCONF"),
                        C_NULL,
                        false,
                        oldinsnm ∉ ["VirtualInstr", "Others"]
                    ) && (deldialog = true)
                    CImGui.EndPopup()
                end
                if YesNoDialog(
                    stcstr("##if delete ins conf", oldinsnm),
                    mlstr("Confirm delete?"),
                    CImGui.ImGuiWindowFlags_AlwaysAutoResize
                )
                    pop!(INSTRCONF, oldinsnm, 0)
                    timed_remotecall_wait(workers()[1], oldinsnm) do oldinsnm
                        pop!(INSTRCONF, oldinsnm, 0)
                    end
                    pop!(INSTRBUFFERVIEWERS, oldinsnm, 0)
                    selectedins = ""
                end
                deldialog && (CImGui.OpenPopup(stcstr("##if delete ins conf", oldinsnm));
                deldialog = false)
            end
            CImGui.PopStyleVar()
            CImGui.EndChild()
            btwidth = CImGui.GetContentRegionAvail().x - unsafe_load(IMGUISTYLE.ItemSpacing.x)
            CImGui.SetCursorPosY(
                CImGui.GetWindowHeight() - 2CImGui.GetFrameHeight() - 2unsafe_load(IMGUISTYLE.ItemSpacing.y)
            )
            CImGui.Separator()
            CImGui.PushStyleVar(CImGui.ImGuiStyleVar_FrameBorderSize, 0)
            CImGui.PushStyleColor(CImGui.ImGuiCol_Button, (0, 0, 0, 0))
            CImGui.Button(
                stcstr(MORESTYLE.Icons.SaveButton, " ", mlstr("Save"), "##qtcf to toml"),
                (btwidth / 2, 2CImGui.GetFrameHeight())
            ) && saveinsconf()

            CImGui.SameLine()

            if CImGui.Button(
                stcstr(MORESTYLE.Icons.NewFile, " ", mlstr("New")),
                (btwidth / 2, 2CImGui.GetFrameHeight())
            )
                synccall_wait([workers()[1]]) do
                    INSTRCONF["New Ins"] = OneInsConf()
                end
                INSTRBUFFERVIEWERS["New Ins"] = Dict{String,InstrBufferViewer}()
            end
            CImGui.PopStyleColor()
            CImGui.PopStyleVar()
            CImGui.EndChild()
            CImGui.NextColumn()

            CImGui.BeginChild("edit qts")
            if selectedins != "" && haskey(INSTRCONF, selectedins)
                if CImGui.BeginTabBar("edit confs and widgets")
                    if CImGui.BeginTabItem(mlstr("Configurations"))
                        CImGui.BeginChild("Configurations")
                        selectedinscf = INSTRCONF[selectedins]
                        ###conf###
                        SeparatorTextColored(MORESTYLE.Colors.HighlightText, mlstr("Basic"))
                        @c IconSelector(mlstr("icon"), &selectedinscf.conf.icon)
                        if @c InputTextRSZ(mlstr("identification string"), &selectedinscf.conf.idn)
                            lstrip(selectedinscf.conf.idn) == "" && (selectedinscf.conf.idn = selectedins)
                        end
                        @c ComboS(mlstr("command type"), &selectedinscf.conf.cmdtype, ["scpi", "tsp", ""])
                        width = CImGui.GetItemRectSize().x / 3
                        CImGui.TextColored(MORESTYLE.Colors.InfoText, mlstr("interface"))
                        CImGui.BeginGroup()
                        if CImGui.Button(stcstr(MORESTYLE.Icons.NewFile, " ", mlstr("input")), (width, Cfloat(0)))
                            push!(selectedinscf.conf.input_labels, string("Input ", length(selectedinscf.conf.input_labels) + 1))
                        end
                        for (i, input) in enumerate(selectedinscf.conf.input_labels)
                            CImGui.PushID(stcstr("Input", i))
                            CImGui.PushItemWidth(width)
                            if @c InputTextRSZ("##Input", &input)
                                input == "" || (selectedinscf.conf.input_labels[i] = input)
                            end
                            CImGui.PopItemWidth()
                            CImGui.SameLine()
                            CImGui.Button(MORESTYLE.Icons.Delete) && deleteat!(selectedinscf.conf.input_labels, i)
                            CImGui.PopID()
                        end
                        CImGui.EndGroup()
                        CImGui.SameLine()
                        CImGui.BeginGroup()
                        if CImGui.Button(stcstr(MORESTYLE.Icons.NewFile, " ", mlstr("output")), (width, Cfloat(0)))
                            push!(
                                selectedinscf.conf.output_labels,
                                string("Output ", length(selectedinscf.conf.output_labels) + 1)
                            )
                        end
                        for (i, output) in enumerate(selectedinscf.conf.output_labels)
                            CImGui.PushID(stcstr("Output", i))
                            CImGui.PushItemWidth(width)
                            if @c InputTextRSZ("##Output", &output)
                                output == "" || (selectedinscf.conf.output_labels[i] = output)
                            end
                            CImGui.PopItemWidth()
                            CImGui.SameLine()
                            CImGui.Button(MORESTYLE.Icons.Delete) && deleteat!(selectedinscf.conf.output_labels, i)
                            CImGui.PopID()
                        end
                        CImGui.EndGroup()
                        CImGui.Text(" ") #空行

                        ###quantities###
                        SeparatorTextColored(MORESTYLE.Colors.HighlightText, mlstr("Variables"))
                        if @c ComboS(mlstr("variables"), &selectedqt, sort(collect(keys(selectedinscf.quantities))))
                            if selectedqt != "" && haskey(selectedinscf.quantities, selectedqt)
                                qtname = selectedqt
                                editqt = deepcopy(selectedinscf.quantities[selectedqt])
                            end
                        end
                        CImGui.SameLine()
                        if CImGui.Button(stcstr(MORESTYLE.Icons.Delete, "##QuantityConf"))
                            pop!(selectedinscf.quantities, selectedqt, 0)
                            timed_remotecall_wait(workers()[1], selectedins, selectedqt) do selectedins, selectedqt
                                pop!(INSTRCONF[selectedins].quantities, selectedqt, 0)
                            end
                            for ibv in values(INSTRBUFFERVIEWERS[selectedins])
                                pop!(ibv.insbuf.quantities, qtname, 0)
                            end
                            selectedqt = ""
                        end
                        CImGui.Text(" ") #空行

                        SeparatorTextColored(MORESTYLE.Colors.HighlightText, mlstr("Edit"))
                        # CImGui.SameLine()
                        if CImGui.Button(stcstr(MORESTYLE.Icons.SaveButton, " ", mlstr("Save"), "##QuantityConf to INSTRCONF"))
                            selectedinscf.quantities[qtname] = deepcopy(editqt)
                            timed_remotecall_wait(workers()[1], selectedins, qtname, editqt) do selectedins, qtname, editqt
                                INSTRCONF[selectedins].quantities[qtname] = editqt
                            end
                            cmdtype = Symbol("@", INSTRCONF[selectedins].conf.cmdtype)
                            synccall_wait([workers()[1]], selectedins, cmdtype, qtname, editqt.cmdheader) do instrnm, cmdtype, qtname, cmd
                                @trycatch mlstr("instrument registration failed!!!") begin
                                    if cmd != ""
                                        Expr(
                                            :macrocall,
                                            cmdtype,
                                            LineNumberNode(@__LINE__, @__FILE__),
                                            instrnm,
                                            qtname,
                                            cmd
                                        ) |> eval
                                    end
                                end
                            end
                            for ibv in values(INSTRBUFFERVIEWERS[selectedins])
                                ibv.insbuf.quantities[qtname] = quantity(qtname, deepcopy(editqt))
                            end
                            haskey(default_insbufs, selectedins) && (
                                default_insbufs[selectedins].quantities[qtname] = quantity(qtname, deepcopy(editqt))
                            )
                        end
                        @c InputTextRSZ(mlstr("variable name"), &qtname)
                        edit(editqt, selectedins)
                        CImGui.EndChild()
                        CImGui.EndTabItem()
                    end
                    if haskey(INSWCONF, selectedins)
                        for (i, widget) in enumerate(INSWCONF[selectedins])
                            ispreserve = true
                            if @c CImGui.BeginTabItem(stcstr(mlstr("Widget"), " ", i), &ispreserve)
                                if CImGui.BeginPopupContextItem()
                                    if CImGui.MenuItem(stcstr(MORESTYLE.Icons.Copy, " ", mlstr("Copy")))
                                        wcopy = deepcopy(widget)
                                        wcopy.name *= " " * mlstr("Copy")
                                        push!(INSWCONF[selectedins], wcopy)
                                    end
                                    CImGui.EndPopup()
                                end
                                # CImGui.BeginChild(stcstr("Widget", i))
                                view(widget)
                                if !haskey(default_insbufs, selectedins)
                                    default_insbufs[selectedins] = InstrBuffer(selectedins)
                                    for (_, qt) in default_insbufs[selectedins].quantities
                                        qt.read = "123456.7890"
                                        if qt isa SweepQuantity
                                            qt.nstep = 100
                                            qt.presenti = 60
                                            qt.elapsedtime = 66.6
                                        end
                                        updatefront!(qt)
                                    end
                                end
                                edit(widget, default_insbufs[selectedins], "", Ref(true), i)
                                # CImGui.EndChild()
                                CImGui.EndTabItem()
                            end
                            ispreserve || CImGui.OpenPopup(stcstr("delete widget ", i))
                            if YesNoDialog(
                                stcstr("delete widget ", i),
                                mlstr("Confirm delete?"),
                                CImGui.ImGuiWindowFlags_AlwaysAutoResize
                            )
                                deleteat!(INSWCONF[selectedins], i)
                            end
                        end
                    end
                    if CImGui.TabItemButton(MORESTYLE.Icons.NewFile)
                        haskey(INSWCONF, selectedins) || (INSWCONF[selectedins] = [])
                        newwnm = "new widget $(length(INSWCONF[selectedins])+1)"
                        push!(INSWCONF[selectedins], InstrWidget(instrnm=selectedins, name=newwnm))
                    end
                    if CImGui.TabItemButton(stcstr(MORESTYLE.Icons.SelectPath, "##configfolder"))
                        DefaultApplication.open(abspath(ENV["QInsControlAssets"]))
                    end
                    ItemTooltip(mlstr("Open configurations folder"))
                    if CImGui.TabItemButton(
                        stcstr(MORESTYLE.Icons.InstrumentsManualRef, "##reloading"),
                        ImGuiTabItemFlags_Trailing
                    )
                        # loadconf()
                        loadinswconf()
                    end
                    ItemTooltip(mlstr("Reload"))
                    CImGui.EndTabBar()
                end
            end
            CImGui.EndChild()
        end
        EndNoClose(own, p_open, popenarg)
    end
end #let

function saveinsconf()
    conffiles = readdir(joinpath(ENV["QInsControlAssets"], "Confs"))
    allins = keys(INSTRCONF)
    for cf in conffiles
        endswith(cf, ".toml") || continue #splitext 而非 split 解包:文件名多点/无点会解包失败抛错
        filename = splitext(cf)[1]
        filename ∉ allins && Base.Filesystem.rm(joinpath(ENV["QInsControlAssets"], "Confs/$cf"))
    end
    extrafiles = readdir(joinpath(ENV["QInsControlAssets"], "ExtraLoad"))
    for ef in extrafiles
        endswith(ef, ".jl") || continue
        filename = splitext(ef)[1]
        filename == "extraload" && continue
        filename ∉ allins && Base.Filesystem.rm(joinpath(ENV["QInsControlAssets"], "ExtraLoad/$ef"))
    end
    for (ins, inscf) in INSTRCONF
        cfpath = joinpath(ENV["QInsControlAssets"], "Confs/$ins.toml")
        readcf = @trypasse TOML.parsefile(cfpath) nothing
        savingcf = todict(inscf)
        if readcf != savingcf
            @trycatch mlstr("saving INSTRCONF failed!!!") begin
                open(cfpath, "w") do file
                    TOML.print(file, savingcf)
                end
            end
        end
    end
    saveinswconf()
end

function saveinswconf()
    widgetfiles = readdir(joinpath(ENV["QInsControlAssets"], "Widgets"))
    allins = keys(INSWCONF)
    for cf in widgetfiles
        filename, filetype = split(cf, '.')
        filetype != "toml" && continue
        filename ∉ allins && Base.Filesystem.rm(joinpath(ENV["QInsControlAssets"], "Widgets/$cf"))
    end
    for (ins, widgets) in INSWCONF
        cfpath = joinpath(ENV["QInsControlAssets"], "Widgets/$ins.toml")
        readcf = @trypasse TOML.parsefile(cfpath) nothing
        if readcf != Dict(w.name => Dict(to_dict(w)) for w in widgets)
            @trycatch mlstr("saving INSWCONF failed!!!") begin
                open(cfpath, "w") do file
                    TOML.print(file, Dict(w.name => to_dict(w) for w in widgets))
                end
            end
        end
    end
end