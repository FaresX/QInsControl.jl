@option mutable struct QImGuiColors
    Text::Vector{Cfloat} = [1.00, 1.00, 1.00, 1.00]
    TextDisabled::Vector{Cfloat} = [0.50, 0.50, 0.50, 1.00]
    WindowBg::Vector{Cfloat} = [0.06, 0.06, 0.06, 0.94]
    ChildBg::Vector{Cfloat} = [0.00, 0.00, 0.00, 0.00]
    PopupBg::Vector{Cfloat} = [0.08, 0.08, 0.08, 0.94]
    Border::Vector{Cfloat} = [0.43, 0.43, 0.50, 0.50]
    BorderShadow::Vector{Cfloat} = [0.00, 0.00, 0.00, 0.00]
    FrameBg::Vector{Cfloat} = [0.16, 0.29, 0.48, 0.54]
    FrameBgHovered::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.40]
    FrameBgActive::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.67]
    TitleBg::Vector{Cfloat} = [0.04, 0.04, 0.04, 1.00]
    TitleBgActive::Vector{Cfloat} = [0.16, 0.29, 0.48, 1.00]
    TitleBgCollapsed::Vector{Cfloat} = [0.00, 0.00, 0.00, 0.51]
    MenuBarBg::Vector{Cfloat} = [0.14, 0.14, 0.14, 1.00]
    ScrollbarBg::Vector{Cfloat} = [0.02, 0.02, 0.02, 0.53]
    ScrollbarGrab::Vector{Cfloat} = [0.31, 0.31, 0.31, 1.00]
    ScrollbarGrabHovered::Vector{Cfloat} = [0.41, 0.41, 0.41, 1.00]
    ScrollbarGrabActive::Vector{Cfloat} = [0.51, 0.51, 0.51, 1.00]
    CheckMark::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    CheckboxSelectedBg::Vector{Cfloat} = [1.00, 1.00, 1.00, 1.00]
    SliderGrab::Vector{Cfloat} = [0.24, 0.52, 0.88, 1.00]
    SliderGrabActive::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    Button::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.40]
    ButtonHovered::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    ButtonActive::Vector{Cfloat} = [0.06, 0.53, 0.98, 1.00]
    Header::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.31]
    HeaderHovered::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.80]
    HeaderActive::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    Separator::Vector{Cfloat} = [0.43, 0.43, 0.50, 0.50]
    SeparatorHovered::Vector{Cfloat} = [0.10, 0.40, 0.75, 0.78]
    SeparatorActive::Vector{Cfloat} = [0.10, 0.40, 0.75, 1.00]
    ResizeGrip::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.20]
    ResizeGripHovered::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.67]
    ResizeGripActive::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.95]
    InputTextCursor::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    TabHovered::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.80]
    Tab::Vector{Cfloat} = [0.18, 0.35, 0.58, 0.86]
    TabSelected::Vector{Cfloat} = [0.20, 0.41, 0.68, 1.00]
    TabSelectedOverline::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    TabDimmed::Vector{Cfloat} = [0.07, 0.10, 0.15, 0.97]
    TabDimmedSelected::Vector{Cfloat} = [0.14, 0.26, 0.42, 1.00]
    TabDimmedSelectedOverline::Vector{Cfloat} = [0.50, 0.50, 0.50, 1.00]
    DockingPreview::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.70]
    DockingEmptyBg::Vector{Cfloat} = [0.20, 0.20, 0.20, 1.00]
    PlotLines::Vector{Cfloat} = [0.61, 0.61, 0.61, 1.00]
    PlotLinesHovered::Vector{Cfloat} = [1.00, 0.43, 0.35, 1.00]
    PlotHistogram::Vector{Cfloat} = [0.90, 0.70, 0.00, 1.00]
    PlotHistogramHovered::Vector{Cfloat} = [1.00, 0.60, 0.00, 1.00]
    TableHeaderBg::Vector{Cfloat} = [0.19, 0.19, 0.20, 1.00]
    TableBorderStrong::Vector{Cfloat} = [0.31, 0.31, 0.35, 1.00]
    TableBorderLight::Vector{Cfloat} = [0.23, 0.23, 0.25, 1.00]
    TableRowBg::Vector{Cfloat} = [0.00, 0.00, 0.00, 0.00]
    TableRowBgAlt::Vector{Cfloat} = [1.00, 1.00, 1.00, 0.06]
    TextLink::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    TextSelectedBg::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.35]
    TreeLines::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.20]
    DragDropTarget::Vector{Cfloat} = [1.00, 1.00, 0.00, 0.90]
    DragDropTargetBg::Vector{Cfloat} = [0.26, 0.59, 0.98, 0.35]
    UnsavedMarker::Vector{Cfloat} = [1.00, 0.60, 0.00, 1.00]
    NavCursor::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.00]
    NavWindowingHighlight::Vector{Cfloat} = [1.00, 1.00, 1.00, 0.70]
    NavWindowingDimBg::Vector{Cfloat} = [0.80, 0.80, 0.80, 0.20]
    ModalWindowDimBg::Vector{Cfloat} = [0.80, 0.80, 0.80, 0.35]
end
Base.getindex(x::QImGuiColors, i::Int) = getproperty(x, fieldnames(QImGuiColors)[i])
Base.setindex!(x::QImGuiColors, v, i::Int) = setproperty!(x, fieldnames(QImGuiColors)[i], v)
@option mutable struct QImGuiStyle
    FontSizeBase::Cfloat = 15
    FontScaleMain::Cfloat = 1
    FontScaleDpi::Cfloat = 1
    Alpha::Cfloat = 0.3
    DisabledAlpha::Cfloat = 0.6
    WindowPadding::Vector{Cfloat} = [8, 8]
    WindowRounding::Cfloat = 0
    WindowBorderSize::Cfloat = 1
    WindowBorderHoverPadding::Cfloat = 4
    WindowMinSize::Vector{Cfloat} = [6, 6]
    WindowTitleAlign::Vector{Cfloat} = [0.0, 0.5]
    WindowMenuButtonPosition::Int32 = ImGuiDir_Left
    ChildRounding::Cfloat = 0
    ChildBorderSize::Cfloat = 1
    PopupRounding::Cfloat = 0
    PopupBorderSize::Cfloat = 1
    FramePadding::Vector{Cfloat} = [4, 3]
    FrameRounding::Cfloat = 0
    FrameBorderSize::Cfloat = 0
    ItemSpacing::Vector{Cfloat} = [8, 4]
    ItemInnerSpacing::Vector{Cfloat} = [4, 4]
    CellPadding::Vector{Cfloat} = [4, 2]
    TouchExtraPadding::Vector{Cfloat} = [0, 0]
    IndentSpacing::Cfloat = 21
    ColumnsMinSpacing::Cfloat = 6
    ScrollbarSize::Cfloat = 14
    ScrollbarRounding::Cfloat = 9
    ScrollbarPadding::Cfloat = 0
    GrabMinSize::Cfloat = 6
    GrabRounding::Cfloat = 0
    LogSliderDeadzone::Cfloat = 4
    ImageBorderSize::Cfloat = 1
    ImageRounding::Cfloat = 0
    TabRounding::Cfloat = 4
    TabBorderSize::Cfloat = 0
    TabMinWidthBase::Cfloat = 50
    TabMinWidthShrink::Cfloat = 5
    TabCloseButtonMinWidthSelected::Cfloat = 4
    TabCloseButtonMinWidthUnselected::Cfloat = 4
    TabBarBorderSize::Cfloat = 1
    TabBarOverlineSize::Cfloat = 2
    TableAngledHeadersAngle::Cfloat = 35
    TableAngledHeadersTextAlign::Vector{Cfloat} = [0.5, 0.0]
    TreeLinesFlags::ImGuiTreeNodeFlags = ImGuiTreeNodeFlags_None
    TreeLinesSize::Cfloat = 4
    TreeLinesRounding::Cfloat = 4
    MenuItemRounding::Cfloat = 0
    SelectableRounding::Cfloat = 0
    DragDropTargetRounding::Cfloat = 4
    DragDropTargetBorderSize::Cfloat = 2
    DragDropTargetPadding::Cfloat = 4
    ColorMarkerSize::Cfloat = 0
    ColorButtonPosition::Int32 = ImGuiDir_Right
    ButtonTextAlign::Vector{Cfloat} = [0.5, 0.5]
    SelectableTextAlign::Vector{Cfloat} = [0, 0]
    InputTextCursorSize::Cfloat = 1
    SeparatorSize::Cfloat = 1
    SeparatorTextBorderSize::Cfloat = 3
    SeparatorTextAlign::Vector{Cfloat} = [0.0, 0.5]
    SeparatorTextPadding::Vector{Cfloat} = [20, 3]
    DisplayWindowPadding::Vector{Cfloat} = [19, 19]
    DisplaySafeAreaPadding::Vector{Cfloat} = [3, 3]
    DockingNodeHasCloseButton::Bool = true
    DockingSeparatorSize::Cfloat = 2
    MouseCursorScale::Cfloat = 1
    AntiAliasedLines::Bool = true
    AntiAliasedLineEnds::Bool = false
    AntiAliasedFill::Bool = true
    #字段集须与 CImGui 的 ImGuiStyle 一一对应(convert/loadstyle 按 fieldnames(ImGuiStyle) 逐字段拷贝)。
    #CurveTessellationMaxError(像素)是旧 CurveTessellationTol(像素²)的平方根:1.12 = √1.25,曲线细分精度不变;
    #AntiAliasedLinesUseTex 已被 Dear ImGui 1.93 移除(抗锯齿线恒用纹理)。旧主题 toml 里的这两个键加载时被忽略
    CurveTessellationMaxError::Cfloat = 1.12
    CircleTessellationMaxError::Cfloat = 0.3
    Colors::QImGuiColors = QImGuiColors()
    HoverStationaryDelay::Cfloat = 0
    HoverDelayShort::Cfloat = 0
    HoverDelayNormal::Cfloat = 0
    HoverFlagsForTooltipMouse::ImGuiHoveredFlags = ImGuiHoveredFlags_None
    HoverFlagsForTooltipNav::ImGuiHoveredFlags = ImGuiHoveredFlags_None
    _MainScale::Cfloat = 1
    _NextFrameFontSizeBase::Cfloat = 18
end
Base.convert(::Type{ImGuiDir}, x::Int32) = ImGuiDir(x)
function Base.convert(::Type{QImGuiStyle}, x::Ptr{ImGuiStyle})
    nx = QImGuiStyle()
    for var in fieldnames(ImGuiStyle)
        var == :Colors && continue
        setproperty!(nx, var, unsafe_load(getproperty(x, var)))
    end
    for i in 1:CImGui.ImGuiCol_COUNT
        nx.Colors[i] = CImGui.c_get(x.Colors, i - 1)
    end
    nx
end
function Base.convert(::Type{Ptr{ImGuiStyle}}, x::QImGuiStyle)
    nx = ImGuiStyle_ImGuiStyle()
    for var in fieldnames(ImGuiStyle)
        var == :Colors && continue
        setproperty!(nx, var, getproperty(x, var))
    end
    for i in 1:CImGui.ImGuiCol_COUNT
        CImGui.c_set!(nx.Colors, i - 1, x.Colors[i])
    end
    nx
end

@option mutable struct QImNodesColors
    NodeBackground::Vector{Cfloat} = [0.2, 0.2, 0.2, 1.0]
    NodeBackgroundHovered::Vector{Cfloat} = [0.29, 0.29, 0.29, 1.0]
    NodeBackgroundSelected::Vector{Cfloat} = [0.29, 0.29, 0.29, 1.0]
    NodeOutline::Vector{Cfloat} = [0.39, 0.39, 0.39, 1.0]
    TitleBar::Vector{Cfloat} = [0.16, 0.29, 0.48, 1.0]
    TitleBarHovered::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.0]
    TitleBarSelected::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.0]
    Link::Vector{Cfloat} = [0.24, 0.52, 0.88, 0.78]
    LinkHovered::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.0]
    LinkSelected::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.0]
    Pin::Vector{Cfloat} = [0.21, 0.59, 0.98, 0.71]
    PinHovered::Vector{Cfloat} = [0.21, 0.59, 0.98, 1.0]
    BoxSelector::Vector{Cfloat} = [0.24, 0.52, 0.88, 0.12]
    BoxSelectorOutline::Vector{Cfloat} = [0.24, 0.52, 0.88, 0.59]
    GridBackground::Vector{Cfloat} = [0.16, 0.16, 0.2, 0.78]
    GridLine::Vector{Cfloat} = [0.78, 0.78, 0.78, 0.16]
    GridLinePrimary::Vector{Cfloat} = [0.94, 0.94, 0.94, 0.24]
    MiniMapBackground::Vector{Cfloat} = [0.1, 0.1, 0.1, 0.59]
    MiniMapBackgroundHovered::Vector{Cfloat} = [0.1, 0.1, 0.1, 0.78]
    MiniMapOutline::Vector{Cfloat} = [0.59, 0.59, 0.59, 0.39]
    MiniMapOutlineHovered::Vector{Cfloat} = [0.59, 0.59, 0.59, 0.78]
    MiniMapNodeBackground::Vector{Cfloat} = [0.78, 0.78, 0.78, 0.39]
    MiniMapNodeBackgroundHovered::Vector{Cfloat} = [0.78, 0.78, 0.78, 1.0]
    MiniMapNodeBackgroundSelected::Vector{Cfloat} = [0.78, 0.78, 0.78, 1.0]
    MiniMapNodeOutline::Vector{Cfloat} = [0.78, 0.78, 0.78, 0.39]
    MiniMapLink::Vector{Cfloat} = [0.24, 0.52, 0.88, 0.78]
    MiniMapLinkSelected::Vector{Cfloat} = [0.26, 0.59, 0.98, 1.0]
    MiniMapCanvas::Vector{Cfloat} = [0.78, 0.78, 0.78, 0.1]
    MiniMapCanvasOutline::Vector{Cfloat} = [0.78, 0.78, 0.78, 0.78]
end
Base.getindex(x::QImNodesColors, i::Int) = getproperty(x, fieldnames(QImNodesColors)[i])
Base.setindex!(x::QImNodesColors, v, i::Int) = setproperty!(x, fieldnames(QImNodesColors)[i], v)
@option mutable struct QImNodesStyle
    GridSpacing::Cfloat = 24
    NodeCornerRounding::Cfloat = 4
    NodePadding::Vector{Cfloat} = [8, 8]
    NodeBorderThickness::Cfloat = 1
    LinkThickness::Cfloat = 3
    LinkLineSegmentsPerLength::Cfloat = 0.1
    LinkHoverDistance::Cfloat = 10
    PinCircleRadius::Cfloat = 4
    PinQuadSideLength::Cfloat = 7
    PinTriangleSideLength::Cfloat = 9.5
    PinLineThickness::Cfloat = 1
    PinHoverRadius::Cfloat = 10
    PinOffset::Cfloat = 0
    MiniMapPadding::Vector{Cfloat} = [8, 8]
    MiniMapOffset::Vector{Cfloat} = [4, 4]
    Flags::ImNodesStyleFlags = ImNodesStyleFlags_NodeOutline | ImNodesStyleFlags_GridLines
    Colors::QImNodesColors = QImNodesColors()
end

@option mutable struct MoreStyleColor
    ClearColor::Vector{Cfloat} = [1.000, 1.000, 1.000, 1.000]
    BgImageTint::Vector{Cfloat} = [1.000, 1.000, 1.000, 0.600]
    HighlightText::Vector{Cfloat} = [1.000, 1.000, 0.000, 1.000]
    InfoText::Vector{Cfloat} = [0.000, 0.855, 1.000, 1.000]
    ErrorText::Vector{Cfloat} = [1.000, 0.000, 0.000, 1.000]
    WarnText::Vector{Cfloat} = [1.000, 1.000, 0.000, 1.000]
    InfoBg::Vector{Cfloat} = [0.000, 0.855, 1.000, 0.6]
    ErrorBg::Vector{Cfloat} = [1.000, 0.000, 0.000, 0.6]
    WarnBg::Vector{Cfloat} = [1.000, 1.000, 0.000, 0.6]
    SweepQuantityBt::Vector{Cfloat} = [0.000, 1.000, 1.000, 0.400]
    SetQuantityBt::Vector{Cfloat} = [1.000, 1.000, 0.000, 0.400]
    ReadQuantityBt::Vector{Cfloat} = [1.000, 0.000, 1.000, 0.400]
    SweepQuantityTxt::Vector{Cfloat} = [1.000, 0.000, 0.000, 1.000]
    SetQuantityTxt::Vector{Cfloat} = [0.000, 1.000, 0.000, 1.000]
    ReadQuantityTxt::Vector{Cfloat} = [0.000, 0.000, 1.000, 1.000]
    ControlButtonPause::Vector{Cfloat} = [0.000, 0.000, 1.000, 1.000]
    StrideCodeBlockBorder::Vector{Cfloat} = [1.000, 0.000, 0.680, 1.000]
    SweepBlockBorder::Vector{Cfloat} = [1.000, 0.750, 0.000, 1.000]
    FreeSweepBlockBorder::Vector{Cfloat} = [0.300, 0.600, 1.000, 1.000]
    NormalBlockBorder::Vector{Cfloat} = [1.000, 1.000, 1.000, 0.600]
    BlockAsyncBorder::Vector{Cfloat} = [0.000, 1.000, 0.000, 0.600]
    BlockObserveBG::Vector{Cfloat} = [0.000, 0.960, 1.000, 0.700]
    BlockObserveReadingBG::Vector{Cfloat} = [1.000, 0.600, 0.000, 0.700]
    BlockIcons::Vector{Cfloat} = [1.000, 0.600, 0.000, 1.000]
    BlockTrycatch::Vector{Cfloat} = [1.000, 0.000, 0.000, 1.000]
    BlockDragdrop::Vector{Cfloat} = [0.000, 0.000, 1.000, 0.400]
    BlockDragdropBorder::Vector{Cfloat} = [0.000, 0.500, 1.000, 1.000]
    ShowTextRect::Vector{Cfloat} = [1.000, 1.000, 0.000, 1.000]
    DAQTaskRunning::Vector{Cfloat} = [0.000, 1.000, 0.000, 1.000]
    DAQTaskToRun::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.400]
    NodeConnected::Vector{Cfloat} = [0.000, 1.000, 0.000, 1.000]
    ImagePin::Vector{Cfloat} = [1.000, 1.000, 0.000, 1.000]
    ImagePinHoveredout::Vector{Cfloat} = [0.000, 0.000, 1.000, 1.000]
    ImagePinDragging::Vector{Cfloat} = [1.000, 0.000, 0.000, 1.000]
    ImagePinLinkId::Vector{Cfloat} = [1.000, 1.000, 1.000, 1.000]
    ToggleButtonOn::Vector{Cfloat} = [0.000, 1.000, 0.000, 1.000]
    ToggleButtonOff::Vector{Cfloat} = [0.600, 0.600, 0.600, 1.000]
    SelectedWidgetBt::Vector{Cfloat} = [0.600, 0.600, 0.000, 0.600]
    ItemBorder::Vector{Cfloat} = [1.000, 1.000, 1.000, 1.000]
    FormatDataBorder::Vector{Cfloat} = [1.000, 1.000, 1.000, 1.000]
    FormatDataGroupBorder::Vector{Cfloat} = [1.000, 1.000, 0.000, 1.000]
    WidgetRect::Vector{Cfloat} = [1.000, 1.000, 1.000, 0.200]
    WidgetRectHovered::Vector{Cfloat} = [1.000, 1.000, 1.000, 0.400]
    WidgetRectDragging::Vector{Cfloat} = [1.000, 1.000, 1.000, 0.600]
    WidgetRectSelected::Vector{Cfloat} = [0.000, 0.000, 1.000, 0.600]
    WidgetBorder::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.200]
    WidgetBorderHovered::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.400]
    WidgetBorderDragging::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.600]
    WidgetBorderSelected::Vector{Cfloat} = [0.000, 1.000, 0.000, 1.000]
    ToolBarBg::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.400]
    IconButton::Vector{Cfloat} = [0.000, 0.320, 0.574, 1.000]
    AccentTop::Vector{Cfloat} = [0.160, 0.460, 0.960, 1.000]
    AccentBottom::Vector{Cfloat} = [0.060, 0.620, 0.980, 1.000]
    SuccessText::Vector{Cfloat} = [0.200, 0.800, 0.400, 1.000]
    SuccessBg::Vector{Cfloat} = [0.200, 0.800, 0.400, 0.600]
    ShadowColor::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.350]
    CardBg::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.000]
    CardBorder::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.000]
    PanelBg::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.000]
    PanelBorder::Vector{Cfloat} = [0.000, 0.000, 0.000, 0.000]
end

@option mutable struct MoreStyleIcon
    File::String = ICONS.ICON_FILE
    OpenFile::String = ICONS.ICON_FILE
    OpenFolder::String = ICONS.ICON_FOLDER
    NewFile::String = ICONS.ICON_CIRCLE_PLUS
    Delete::String = ICONS.ICON_TRASH_CAN
    DataFormatter::String = ICONS.ICON_FILE_EXPORT

    Preferences::String = ICONS.ICON_GEAR
    CommonSetting::String = ICONS.ICON_ADDRESS_BOOK
    StyleSetting::String = ICONS.ICON_PALETTE
    SaveButton::String = ICONS.ICON_FLOPPY_DISK
    SelectPath::String = ICONS.ICON_MAP

    CPUMonitor::String = ICONS.ICON_COMPUTER
    ServerMonitor::String = ICONS.ICON_SERVER

    Instruments::String = ICONS.ICON_TOOLBOX
    InstrumentsSetting::String = ICONS.ICON_BOOK_JOURNAL_WHILLS
    InstrumentsManualRef::String = ICONS.ICON_ROTATE
    InstrumentsAutoRef::String = ICONS.ICON_REPEAT
    ShowCol::String = ICONS.ICON_EYE

    InstrumentsOverview::String = ICONS.ICON_BOOK_BIBLE
    InstrumentsDAQ::String = ICONS.ICON_CIRCLE_RADIATION
    TaskButton::String = ICONS.ICON_FLAG
    RunTask::String = ICONS.ICON_CIRCLE_PLAY
    BlockTask::String = ICONS.ICON_CIRCLE_PAUSE
    InterruptTask::String = ICONS.ICON_CIRCLE_STOP
    View::String = ICONS.ICON_EYE
    Edit::String = ICONS.ICON_PEN
    Copy::String = ICONS.ICON_WINDOW_RESTORE
    Paste::String = ICONS.ICON_PASTE
    Load::String = ICONS.ICON_SCREWDRIVER_WRENCH
    Rename::String = ICONS.ICON_PEN_TO_SQUARE
    Undo::String = ICONS.ICON_ROTATE_LEFT
    Redo::String = ICONS.ICON_ROTATE_RIGHT
    Plot::String = ICONS.ICON_CHART_AREA
    Datai::String = ICONS.ICON_CHART_COLUMN
    Update::String = ICONS.ICON_CLOUD_ARROW_UP
    InsertUp::String = ICONS.ICON_CIRCLE_ARROW_UP
    InsertDown::String = ICONS.ICON_CIRCLE_ARROW_DOWN
    InsertInside::String = ICONS.ICON_CIRCLE_ARROW_RIGHT
    Convert::String = ICONS.ICON_RIGHT_LEFT

    CodeBlock::String = ICONS.ICON_SITEMAP
    StrideCodeBlock::String = ICONS.ICON_RAINBOW
    BranchBlock::String = ICONS.ICON_CODE_BRANCH
    SweepBlock::String = ICONS.ICON_VOLCANO
    FreeSweepBlock::String = ICONS.ICON_YIN_YANG
    SettingBlock::String = ICONS.ICON_GEARS
    ReadingBlock::String = ICONS.ICON_BOOK_OPEN
    LogBlock::String = ICONS.ICON_CLOUD_ARROW_DOWN
    WriteBlock::String = ICONS.ICON_UPLOAD
    QueryBlock::String = ICONS.ICON_ARROW_DOWN_UP_ACROSS_LINE
    ReadBlock::String = ICONS.ICON_DOWNLOAD
    FeedbackBlock::String = ICONS.ICON_RECYCLE

    Circuit::String = ICONS.ICON_MICROCHIP
    ResetCoord::String = ICONS.ICON_UP_DOWN_LEFT_RIGHT
    UniversalNode::String = ICONS.ICON_LEFT_RIGHT
    GroundNode::String = ICONS.ICON_PLUG_CIRCLE_BOLT
    ResistanceNode::String = ICONS.ICON_ROAD_BARRIER
    Trilink21Node::String = ICONS.ICON_CODE_FORK
    Trilink12Node::String = ICONS.ICON_CODE_FORK
    SampleHolderNode::String = ICONS.ICON_MICROCHIP

    InstrumentsRegister::String = ICONS.ICON_MICROSCOPE
    InstrumentsSeach::String = ICONS.ICON_GLOBE
    InstrumentsAutoDetect::String = ICONS.ICON_MAGNIFYING_GLASS

    HoldPin::String = ICONS.ICON_TROWEL

    Help::String = ICONS.ICON_BOOK_TANAKH
    Console::String = ICONS.ICON_CREDIT_CARD
    SendMsg::String = ICONS.ICON_PAPER_PLANE
    Metrics::String = ICONS.ICON_EYE
    Logger::String = ICONS.ICON_BOX_ARCHIVE
    CopyIcon::String = ICONS.ICON_SQUARE_VIRUS
    HelpPad::String = ICONS.ICON_ENVELOPE_CIRCLE_CHECK
    About::String = ICONS.ICON_SPLOTCH

    Assistant::String = ICONS.ICON_DHARMACHAKRA
    AIAssistant::String = ICONS.ICON_ROBOT
    WebDashboard::String = ICONS.ICON_GLOBE
end

@option mutable struct MoreStyleVariable
    FontPath::String = joinpath(ENV["QInsControlAssets"], "Fonts/HarmonyOS_Sans_SC_Regular.ttf")
    ImGuiScale::Cfloat = 1
    BigIconSize::Cint = 24
    BlockBorderSize::Cfloat = 2
    BlockDragdropBorderSize::Cfloat = 2
    TextRectRounding::Cfloat = 0
    TextRectThickness::Cfloat = 2
    TextRectPadding::Vector{Cfloat} = [6, 6]
    PinShapeInput::UInt32 = lib.ImNodesPinShape_Circle
    PinShapeOutput::UInt32 = lib.ImNodesPinShape_Triangle
    MiniMapFraction::Cfloat = 0.2
    MiniMapLocation::UInt32 = lib.ImNodesMiniMapLocation_TopRight
    WidgetBorderThickness::Cfloat = 1
    ContainerBlockWindowPadding::Vector{Cfloat} = [18, 18]
    MakieTheme::String = "default"
    ShadowRadius::Cfloat = 24
    AnimSpeed::Cfloat = 1
    ToastDuration::Cfloat = 4
    Wallpaper::String = ""
    CardRounding::Cfloat = 8
    CardPadding::Vector{Cfloat} = [8.0, 8.0]
end

@option mutable struct MoreStyle
    Variables::MoreStyleVariable = MoreStyleVariable()
    Colors::MoreStyleColor = MoreStyleColor()
    Icons::MoreStyleIcon = MoreStyleIcon()
end

@option mutable struct UnionStyle
    imguistyle::QImGuiStyle = QImGuiStyle()
    imnodesstyle::QImNodesStyle = QImNodesStyle()
    morestyle::MoreStyle = MoreStyle()
end

global IMGUISTYLE::Ptr{CImGui.lib.ImGuiStyle}
global IMGUISTYLE_REF::Ref{Ptr{ImGuiStyle}} = Ref(ImGuiStyle_ImGuiStyle())
#Ref 里存的是自有 C 侧分配(非 live ctx 样式),换新时必须 destroy 旧的,否则每次换主题泄漏一份 ImGuiStyle
function setimguistyleref!(p::Ptr{ImGuiStyle})
    IMGUISTYLE_REF[] == p && return
    old = IMGUISTYLE_REF[]
    IMGUISTYLE_REF[] = p
    try
        old == C_NULL || ImGuiStyle_destroy(old)
    catch e
        @warn "[$(now())]\nfailed to destroy old ImGuiStyle" exception = e
    end
end
#QImGuiStyle 版本:主题自带的样式快照(非 C 侧分配),直接替换引用,不参与 destroy 生命周期
function setimguistyleref!(s::QImGuiStyle)
    IMGUISTYLE_REF[] = s
    return
end
global IMNODESSTYLE::Ptr{CImGui.lib.ImNodesStyle}
global MORESTYLE::MoreStyle
const STYLES = Dict{String,UnionStyle}()

let
    nodeoutline::Bool = false
    gridlines::Bool = false
    colors::String = ""
    output_dest::Cint = 0
    output_only_modified::Bool = true
    filter::Ptr{ImGuiTextFilter} = ImGuiTextFilter_ImGuiTextFilter(C_NULL)
    push!(init_funcs, () -> filter = ImGuiTextFilter_ImGuiTextFilter(C_NULL))
    alpha_flags::CImGui.ImGuiColorEditFlags = 0
    global function ShowStyleEditor(style_ref::QImNodesStyle)
        if @c ComboS(mlstr("Colors"), &colors, ["Dark", "Light", "Classic"])
            if colors == "Dark"
                imnodes_StyleColorsDark(IMNODESSTYLE)
            elseif colors == "Light"
                imnodes_StyleColorsLight(IMNODESSTYLE)
            elseif colors == "Classic"
                imnodes_StyleColorsClassic(IMNODESSTYLE)
            end
        end
        # imnodesstyle = imnodes_GetStyle()
        if CImGui.Button(mlstr("Save Ref"))
            for var in fieldnames(lib.ImNodesStyle)
                var == :Colors && continue
                setproperty!(style_ref, var, unsafe_load(getproperty(IMNODESSTYLE, var)))
            end
            storecolors = Cuint[]
            for i in eachindex(instances(lib.ImNodesCol_)[1:(end-1)])
                push!(storecolors, CImGui.c_get(IMNODESSTYLE.Colors, i - 1))
            end
            style_ref.Colors = QImNodesColors(CImGui.ColorConvertU32ToFloat4.(storecolors)...)
        end
        CImGui.SameLine()
        if CImGui.Button(mlstr("Revert Ref"))
            for var in fieldnames(lib.ImNodesStyle)
                var == :Colors && continue
                setproperty!(IMNODESSTYLE, var, getproperty(style_ref, var))
            end
            for i in eachindex(instances(lib.ImNodesCol_)[1:(end-1)])
                CImGui.c_set!(IMNODESSTYLE.Colors, i - 1, CImGui.ColorConvertFloat4ToU32(style_ref.Colors[i]))
            end
        end
        CImGui.SameLine()
        ShowHelpMarker(
            mlstr(
                """
                Save/Revert in local non-persistent storage.
                Default Colors definition are not affected.
                Use "Export" below to save them somewhere.
                """
            )
        )
        if CImGui.BeginTabBar("ImNodesStyle")
            if CImGui.BeginTabItem(mlstr("Variables"))
                for var in fieldnames(lib.ImNodesStyle)
                    if fieldtype(lib.ImNodesStyle, var) == Cfloat
                        CImGui.DragFloat(
                            stcstr(var),
                            getproperty(IMNODESSTYLE, var),
                            1.0, 0, 120, "%.3f",
                            CImGui.ImGuiSliderFlags_AlwaysClamp
                        )
                    elseif fieldtype(lib.ImNodesStyle, var) == ImVec2
                        CImGui.DragFloat2(
                            stcstr(var),
                            getproperty(IMNODESSTYLE, var),
                            1.0, 0, 120, "%.3f",
                            CImGui.ImGuiSliderFlags_AlwaysClamp
                        )
                    end
                end
                for flag in instances(lib.ImNodesStyleFlags_)
                    CImGui.CheckboxFlags(stcstr(flag), IMNODESSTYLE.Flags, flag)
                end
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Colors"))
                if CImGui.Button(mlstr("Export"))
                    if output_dest == 0
                        CImGui.LogToClipboard()
                    else
                        CImGui.LogToTTY()
                    end
                    CImGui.LogText("ImVec4* colors = imnodes_GetStyle().colors;\n")
                    for col in instances(lib.ImNodesCol_)[1:(end-1)]
                        if !output_only_modified || style_ref.Colors[Int(col)+1] != CImGui.c_get(IMNODESSTYLE.Colors, col)
                            CImGui.LogText(
                                string(
                                    "colors[$col] = ",
                                    round.(CImGui.ColorConvertU32ToFloat4(CImGui.c_get(IMNODESSTYLE.Colors, col)); digits=2),
                                    "\n"
                                )
                            )
                        end
                    end
                    CImGui.LogFinish()
                end
                CImGui.SameLine()
                CImGui.SetNextItemWidth(120)
                @c CImGui.Combo("##output_type", &output_dest, stcstr(mlstr("To Clipboard"), "\0", mlstr("To TTY"), "\0"))
                CImGui.SameLine()
                @c CImGui.Checkbox(mlstr("Only Modified Colors"), &output_only_modified)
                ImGuiTextFilter_Draw(filter, mlstr("Filter colors"))
                if CImGui.RadioButton(mlstr("Opaque"), alpha_flags == ImGuiColorEditFlags_AlphaBar)
                    alpha_flags = ImGuiColorEditFlags_AlphaOpaque
                end
                CImGui.SameLine()
                if CImGui.RadioButton(mlstr("Alpha"), alpha_flags == ImGuiColorEditFlags_None)
                    alpha_flags = ImGuiColorEditFlags_None
                end
                CImGui.SameLine()
                if CImGui.RadioButton(mlstr("Both"), alpha_flags == ImGuiColorEditFlags_AlphaPreviewHalf)
                    alpha_flags = ImGuiColorEditFlags_AlphaPreviewHalf
                end
                CImGui.SameLine()
                ShowHelpMarker(
                    mlstr(
                        """
                        In the color list:
                        Left-click on color square to open color picker,
                        Right-click to open edit options menu.
                        """
                    )
                )
                CImGui.BeginChild("imnodes Colors", (0, 0), false, CImGui.ImGuiWindowFlags_HorizontalScrollbar)
                for col in instances(lib.ImNodesCol_)[1:(end-1)]
                    CImGui.PushID(string(col))
                    ImGuiTextFilter_PassFilter(filter, pointer(string(col)), C_NULL) || continue
                    col_imvec4 = CImGui.ColorConvertU32ToFloat4(CImGui.c_get(IMNODESSTYLE.Colors, col))
                    col_arr = [col_imvec4.x, col_imvec4.y, col_imvec4.z, col_imvec4.w]
                    CImGui.ColorEdit4(stcstr(col), col_arr, CImGui.ImGuiColorEditFlags_AlphaBar | alpha_flags)
                    CImGui.c_set!(IMNODESSTYLE.Colors, col, CImGui.ColorConvertFloat4ToU32(col_arr))
                    if CImGui.ColorConvertFloat4ToU32(style_ref.Colors[Int(col)+1]) != CImGui.c_get(IMNODESSTYLE.Colors, col)
                        CImGui.PushID(stcstr(col))
                        CImGui.SameLine()
                        CImGui.Button(mlstr("Save")) && (style_ref.Colors[Int(col)+1] = CImGui.ColorConvertU32ToFloat4(CImGui.c_get(IMNODESSTYLE.Colors, col)))
                        CImGui.SameLine()
                        CImGui.Button(mlstr("Revert")) && CImGui.c_set!(
                            IMNODESSTYLE.Colors, col, CImGui.ColorConvertFloat4ToU32(style_ref.Colors[Int(col)+1])
                        )
                        CImGui.PopID()
                    end
                    CImGui.PopID()
                end
                CImGui.EndChild()
                CImGui.EndTabItem()
            end
            CImGui.EndTabBar()
        end
    end
end

let
    output_dest::Cint = 0
    output_only_modified::Bool = true
    filter::Ptr{ImGuiTextFilter} = ImGuiTextFilter_ImGuiTextFilter(C_NULL)
    push!(init_funcs, () -> filter = ImGuiTextFilter_ImGuiTextFilter(C_NULL))
    alpha_flags::CImGui.ImGuiColorEditFlags = 0
    icons_filter::Ptr{ImGuiTextFilter} = ImGuiTextFilter_ImGuiTextFilter(C_NULL)
    push!(init_funcs, () -> icons_filter = ImGuiTextFilter_ImGuiTextFilter(C_NULL))
    icon_to_clipboard::String = ""
    global function ShowStyleEditor(style_ref::MoreStyle)
        global MORESTYLE
        if CImGui.Button(mlstr("Save Ref"))
            for var in fieldnames(MoreStyle)
                setproperty!(style_ref, var, deepcopy(getproperty(MORESTYLE, var)))
            end
        end
        CImGui.SameLine()
        if CImGui.Button(mlstr("Revert Ref"))
            for var in fieldnames(MoreStyle)
                setproperty!(MORESTYLE, var, deepcopy(getproperty(style_ref, var)))
            end
        end
        CImGui.SameLine()
        ShowHelpMarker(
            mlstr(
                """
                Save/Revert in local non-persistent storage.
                Default Colors definition are not affected.
                Use "Export" below to save them somewhere.
                """
            )
        )
        if CImGui.BeginTabBar("MoreStyle")
            if CImGui.BeginTabItem(mlstr("Variables"))
                ft = MORESTYLE.Variables.FontPath
                inputft = @c InputTextRSZ("##font", &ft)
                CImGui.SameLine()
                selectft = CImGui.Button(stcstr(MORESTYLE.Icons.SelectPath, "##Fonts"))
                CImGui.SameLine()
                CImGui.Text(mlstr("font"))
                selectft && (ft = pick_file(abspath(ft); filterlist="ttf,ttc,otf"))
                (inputft || selectft) && isvalidpath(ft) && (MORESTYLE.Variables.FontPath = ft)
                @c CImGui.DragInt(
                    mlstr("BigIconSize"), &MORESTYLE.Variables.BigIconSize,
                    1, 0, 60, "%d", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("BlockBorderSize"), &MORESTYLE.Variables.BlockBorderSize,
                    1, 1, 24, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("BlockDragdropBorderSize"), &MORESTYLE.Variables.BlockDragdropBorderSize,
                    1, 0, 24, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("TextRectRounding"), &MORESTYLE.Variables.TextRectRounding,
                    1, 0, 60, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("TextRectThickness"), &MORESTYLE.Variables.TextRectThickness,
                    1, 0, 60, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("WidgetBorderThickness"), &MORESTYLE.Variables.WidgetBorderThickness,
                    1, 0, 60, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                CImGui.DragFloat2(
                    mlstr("TextRectPadding"), MORESTYLE.Variables.TextRectPadding,
                    1, 0, 60, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                inpin = string(lib.ImNodesPinShape_(MORESTYLE.Variables.PinShapeInput))
                if @c ComboS(mlstr("Input PinShape"), &inpin, string.(instances(lib.ImNodesPinShape_)))
                    MORESTYLE.Variables.PinShapeInput = getproperty(lib, Symbol(inpin))
                end
                outpin = string(lib.ImNodesPinShape_(MORESTYLE.Variables.PinShapeOutput))
                if @c ComboS(mlstr("Output PinShape"), &outpin, string.(instances(lib.ImNodesPinShape_)))
                    MORESTYLE.Variables.PinShapeOutput = getproperty(lib, Symbol(outpin))
                end
                @c CImGui.DragFloat(
                    mlstr("Minimap Fraction"),
                    &MORESTYLE.Variables.MiniMapFraction,
                    0.1, 0.1, 1, "%.1f",
                    CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                minimaplocation = string(lib.ImNodesMiniMapLocation_(MORESTYLE.Variables.MiniMapLocation))
                if @c ComboS(mlstr("Minimap Location"), &minimaplocation, string.(instances(lib.ImNodesMiniMapLocation_)))
                    MORESTYLE.Variables.MiniMapLocation = getproperty(lib, Symbol(minimaplocation))
                end
                CImGui.DragFloat2(
                    mlstr("ContainerBlockWindowPadding"), MORESTYLE.Variables.ContainerBlockWindowPadding,
                    1, 0, 60, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                if @c ComboS(mlstr("Makie Theme"), &MORESTYLE.Variables.MakieTheme, keys(MAKIETHEMES))
                    toimguitheme!(get!(MAKIETHEMES, MORESTYLE.Variables.MakieTheme, "default"))
                end
                @c CImGui.DragFloat(
                    mlstr("ShadowRadius"), &MORESTYLE.Variables.ShadowRadius,
                    1, 0, 64, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("CardRounding"), &MORESTYLE.Variables.CardRounding,
                    1, 0, 32, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                CImGui.DragFloat2(
                    mlstr("CardPadding"), MORESTYLE.Variables.CardPadding,
                    0.5, 0, 32, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("AnimSpeed"), &MORESTYLE.Variables.AnimSpeed,
                    0.05, 0, 3, "%.2f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("ToastDuration"), &MORESTYLE.Variables.ToastDuration,
                    0.5, 1, 30, "%.1f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                wppath = MORESTYLE.Variables.Wallpaper
                inputwp = @c InputTextRSZ("##wallpaper", &wppath)
                CImGui.SameLine()
                selectwp = CImGui.Button(stcstr(MORESTYLE.Icons.SelectPath, "##Wallpapers"))
                CImGui.SameLine()
                CImGui.Text(mlstr("wallpaper"))
                bgdir = joinpath(ENV["QInsControlAssets"], "Styles/Backgrounds")
                selectwp && (wppath = pick_file(isdir(bgdir) ? bgdir : ENV["QInsControlAssets"]; filterlist="png,jpg,jpeg,bmp,gif"))
                (inputwp || selectwp) && (MORESTYLE.Variables.Wallpaper = wppath)
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Colors"))
                if CImGui.Button(mlstr("Export"))
                    if output_dest == 0
                        CImGui.LogToClipboard()
                    else
                        CImGui.LogToTTY()
                    end
                    CImGui.LogText("ImVec4* colors = imnodes_GetStyle().colors;\n")
                    for col in fieldnames(MoreStyleColor)
                        if !output_only_modified || getproperty(style_ref.Colors, col) != getproperty(MORESTYLE.Colors, col)
                            CImGui.LogText(string("colors[$col] = ", getproperty(MORESTYLE.Colors, col), "\n"))
                        end
                    end
                    CImGui.LogFinish()
                end
                CImGui.SameLine()
                CImGui.SetNextItemWidth(120)
                @c CImGui.Combo("##output_type", &output_dest, stcstr(mlstr("To Clipboard"), "\0", mlstr("To TTY"), "\0"))
                CImGui.SameLine()
                @c CImGui.Checkbox(mlstr("Only Modified Colors"), &output_only_modified)
                ImGuiTextFilter_Draw(filter, mlstr("Filter colors"))
                if CImGui.RadioButton(mlstr("Opaque"), alpha_flags == ImGuiColorEditFlags_AlphaOpaque)
                    alpha_flags = ImGuiColorEditFlags_AlphaOpaque
                end
                CImGui.SameLine()
                if CImGui.RadioButton(mlstr("Alpha"), alpha_flags == ImGuiColorEditFlags_None)
                    alpha_flags = ImGuiColorEditFlags_None
                end
                CImGui.SameLine()
                if CImGui.RadioButton(mlstr("Both"), alpha_flags == ImGuiColorEditFlags_AlphaPreviewHalf)
                    alpha_flags = ImGuiColorEditFlags_AlphaPreviewHalf
                end
                CImGui.SameLine()
                ShowHelpMarker(
                    mlstr(
                        """
                        In the color list:
                        Left-click on color square to open color picker,
                        Right-click to open edit options menu.
                        """
                    )
                )
                CImGui.BeginChild("Colors", (0, 0), false, CImGui.ImGuiWindowFlags_HorizontalScrollbar)
                for color in fieldnames(MoreStyleColor)
                    ImGuiTextFilter_PassFilter(filter, pointer(string(color)), C_NULL) || continue
                    CImGui.ColorEdit4(
                        stcstr(color),
                        getproperty(MORESTYLE.Colors, color),
                        CImGui.ImGuiColorEditFlags_AlphaBar | alpha_flags
                    )
                    if getproperty(style_ref.Colors, color) != getproperty(MORESTYLE.Colors, color)
                        CImGui.PushID(stcstr(color))
                        CImGui.SameLine()
                        if CImGui.Button(mlstr("Save"))
                            getproperty(style_ref.Colors, color) .= getproperty(MORESTYLE.Colors, color)
                        end
                        CImGui.SameLine()
                        if CImGui.Button(mlstr("Revert"))
                            getproperty(MORESTYLE.Colors, color) .= getproperty(style_ref.Colors, color)
                        end
                        CImGui.PopID()
                    end
                end
                CImGui.EndChild()
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Icons"))
                icons = fieldnames(MoreStyleIcon)
                ImGuiTextFilter_Draw(icons_filter, "Filter icons")
                # CImGui.SameLine()
                # if @c IconSelector("To Clipboard", &icon_to_clipboard)
                #     CImGui.LogToClipboard()
                #     CImGui.LogText(icon_to_clipboard)
                #     CImGui.LogFinish()
                # end
                CImGui.BeginChild("Icons")
                CImGui.Columns(3, C_NULL, false)
                for icon in icons
                    ImGuiTextFilter_PassFilter(icons_filter, pointer(string(icon)), C_NULL) || continue
                    editicon = getproperty(MORESTYLE.Icons, icon)
                    @c IconSelector(stcstr(icon), &editicon)
                    setproperty!(MORESTYLE.Icons, icon, editicon)
                    CImGui.NextColumn()
                end
                CImGui.EndChild()
                CImGui.EndTabItem()
            end
            CImGui.EndTabBar()
        end
    end
end

function loadstyle(style_ref::QImGuiStyle)
    setimguistyleref!(style_ref)
    for var in fieldnames(ImGuiStyle)
        var == :Colors && continue
        setproperty!(IMGUISTYLE, var, unsafe_load(getproperty(IMGUISTYLE_REF[], var)))
    end
    for i in 0:(CImGui.ImGuiCol_COUNT-1)
        CImGui.c_set!(IMGUISTYLE.Colors, i, CImGui.c_get(IMGUISTYLE_REF[].Colors, i))
    end
end
function loadstyle(style_ref::QImNodesStyle)
    for var in fieldnames(lib.ImNodesStyle)
        var == :Colors && continue
        setproperty!(IMNODESSTYLE, var, getproperty(style_ref, var))
    end
    for i in eachindex(instances(lib.ImNodesCol_)[1:(end-1)])
        CImGui.c_set!(IMNODESSTYLE.Colors, i - 1, CImGui.ColorConvertFloat4ToU32(style_ref.Colors[i]))
    end
end
function loadstyle(style_ref::MoreStyle)
    for var in fieldnames(MoreStyleVariable)
        setproperty!(MORESTYLE.Variables, var, getproperty(style_ref.Variables, var))
        var == :MakieTheme && (toimguitheme!(get!(MAKIETHEMES, style_ref.Variables.MakieTheme, Theme())))
    end
    for var in fieldnames(MoreStyleColor)
        getproperty(MORESTYLE.Colors, var) .= getproperty(style_ref.Colors, var)
    end
    for var in fieldnames(MoreStyleIcon)
        setproperty!(MORESTYLE.Icons, var, getproperty(style_ref.Icons, var))
    end
end
function loadstyle(ustyle::UnionStyle)
    for s in fieldnames(UnionStyle)
        loadstyle(getproperty(ustyle, s))
    end
end

# —— 主题壁纸实时调参器:渐变/光晕参数实时预览,保存写 <主题名>.png 并全窗口即时生效 ——
mutable struct WallpaperDesigner
    c1::Vector{Cfloat}      # 渐变起点(暗角)
    c2::Vector{Cfloat}      # 渐变终点
    glowc::Vector{Cfloat}   # 光晕颜色
    glows::Cfloat           # 光晕强度
    glowr::Cfloat           # 光晕半径
    center::Vector{Cfloat}  # 光晕中心(归一化坐标)
    theme::String           # 当前编辑的主题名
    key::Tuple              # 上次生成预览的参数快照
end
const WALLDESIGNER = WallpaperDesigner(
    [0.8, 0.85, 0.88], [0.87, 0.96, 0.95], [0.3, 0.5, 0.8], 0.18f0, 0.5f0, [0.76, 0.26], "", ())
const WALLPREVIEW = Ref{Union{Nothing,CImGui.ImTextureRef}}(nothing)
const WALLPREVIEWW = 320
const WALLPREVIEWH = 180

# 与 scripts/make_theme_wallpapers.jl 同一套派生公式:从主题 WindowBg + 强调色得初始参数。
# 若主题 toml 保存过 [wallpaper] 调参段(Save 时写入),则优先读取——保证预览与已应用
# 的壁纸文件一致(否则重启后派生 Reset 回默认,预览与用户保存的壁纸不匹配)。
function derivewallpaperparams!(theme::String=CONF.Style.default)
    u = get(STYLES, theme, nothing)
    isnothing(u) && return
    tomlp = joinpath(CONF.Style.dir, "$theme.toml")
    if isfile(tomlp)
        saved = @trypasse get(TOML.parsefile(tomlp), "wallpaper", nothing) nothing
        if saved isa Dict && haskey(saved, "c1") && haskey(saved, "glows")
            try
                WALLDESIGNER.c1 = Cfloat.(saved["c1"])
                WALLDESIGNER.c2 = Cfloat.(saved["c2"])
                WALLDESIGNER.glowc = Cfloat.(saved["glowc"])
                WALLDESIGNER.glows = Cfloat(saved["glows"])
                WALLDESIGNER.glowr = Cfloat(saved["glowr"])
                WALLDESIGNER.center = Cfloat.(saved["center"])
                WALLDESIGNER.theme = theme
                WALLDESIGNER.key = ()
                return
            catch
            end
        end
    end
    u = get(STYLES, theme, nothing)
    isnothing(u) && return
    wb = collect(Float64, u.imguistyle.Colors.WindowBg)[1:3]
    isdark = isthemedark(wb)
    accent = collect(Float64, u.morestyle.Colors.AccentBottom[1:3])
    WALLDESIGNER.c1 = Cfloat.(isdark ? darkencolor(wb, 0.30) : darkencolor(wb, 0.12))
    WALLDESIGNER.c2 = Cfloat.(isdark ? liftcolor(mixcolor(wb, accent, 0.10), 0.05) : liftcolor(mixcolor(wb, accent, 0.16), 0.04))
    WALLDESIGNER.glowc = Cfloat.(isdark ? mixcolor(accent, [1.0, 1.0, 1.0], 0.15) : accent)
    WALLDESIGNER.glows = Cfloat(isdark ? 0.20 : 0.18)
    WALLDESIGNER.glowr = 0.5f0
    WALLDESIGNER.center = [0.76f0, 0.26f0]
    WALLDESIGNER.theme = theme
    WALLDESIGNER.key = ()
    return
end

# 壁纸合成:c1/c2 的 alpha = 该端壁纸的不透明度(向主题 WindowBg 底色混合,可做
# "一端更透"的渐变);glow alpha 作为光晕强度系数。输出为不透明 PNG(合成已烘焙,
# 11 个壁纸窗口共享同一文件,渲染端无需再处理透明)。
function theme_wallpaper_image(w::Int, h::Int, c1, c2; glow_center, glow_color, glow_strength, glow_radius, winbg)
    n0f8 = getfield(
        first(mm for (id, mm) in Base.loaded_modules if id.name == "FixedPointNumbers"), :N0f8
    )
    wb = Float64.(winbg[1:3])
    a1 = min(1.0, max(0.0, c1[4]))
    a2 = min(1.0, max(0.0, c2[4]))
    ag = min(1.0, max(0.0, glow_color[4]))
    img = Matrix{RGBA{n0f8}}(undef, h, w)
    for y in 1:h, x in 1:w
        t = 0.5 * (x / w + y / h)
        α = a1 + (a2 - a1) * t
        r = c1[1] + (c2[1] - c1[1]) * t
        g = c1[2] + (c2[2] - c1[2]) * t
        b = c1[3] + (c2[3] - c1[3]) * t
        d = hypot((x - 1) / w - glow_center[1], (y - 1) / h - glow_center[2])
        f = glow_strength * ag * exp(-(d / glow_radius)^2)
        r += (glow_color[1] - r) * f
        g += (glow_color[2] - g) * f
        b += (glow_color[3] - b) * f
        r = wb[1] * (1 - α) + r * α
        g = wb[2] * (1 - α) + g * α
        b = wb[3] * (1 - α) + b * α
        img[y, x] = RGBA{n0f8}(min(1.0, max(0.0, r)), min(1.0, max(0.0, g)), min(1.0, max(0.0, b)), 1.0)
    end
    img
end

# 保存全尺寸 PNG 并让所有窗口即时生效(清纹理缓存 + applytheme! 重广播)
function savewallpaperpng!(theme::String=CONF.Style.default)
    isempty(theme) && return
    dir = joinpath(ENV["QInsControlAssets"], "Styles/Backgrounds")
    isdir(dir) || mkpath(dir)
    path = joinpath(dir, "$theme.png")
    u = get(STYLES, theme, nothing)
    isnothing(u) && return
    FileIO.save(path, theme_wallpaper_image(1600, 900, WALLDESIGNER.c1, WALLDESIGNER.c2;
        glow_center=(WALLDESIGNER.center[1], WALLDESIGNER.center[2]),
        glow_color=WALLDESIGNER.glowc, glow_strength=WALLDESIGNER.glows, glow_radius=WALLDESIGNER.glowr,
        winbg=u.imguistyle.Colors.WindowBg))
    u.morestyle.Variables.Wallpaper = "Styles/Backgrounds/$theme.png"
    tomlo = joinpath(CONF.Style.dir, "$theme.toml")
    isfile(tomlo) && @trycatch mlstr("saving wallpaper token failed!!!") begin
        t = TOML.parsefile(tomlo)
        t["morestyle"]["Variables"]["Wallpaper"] = "Styles/Backgrounds/$theme.png"
        # 调参参数随主题持久化(重启后调参器读取,保证预览与已应用壁纸一致)
        t["wallpaper"] = Dict(
            "c1" => collect(Float64.(WALLDESIGNER.c1)),
            "c2" => collect(Float64.(WALLDESIGNER.c2)),
            "glowc" => collect(Float64.(WALLDESIGNER.glowc)),
            "glows" => Float64(WALLDESIGNER.glows),
            "glowr" => Float64(WALLDESIGNER.glowr),
            "center" => collect(Float64.(WALLDESIGNER.center)),
        )
        open(tomlo, "w") do io
            TOML.print(io, t)
        end
    end
    destroyimage!(path)
    applytheme!(; applywallpaper=true)
    return
end

# 主题应用中枢:CLEARCOLOR 与 MORESTYLE.Colors.ClearColor 共享同一向量(原地更新即热更);
# 壁纸归属判定:与某套主题同名的壁纸(<ThemeName>.png)属于主题机制,随主题切换;
# 其余路径(出厂默认图、用户自选文件)属于用户。启动路径(applywallpaper=false)只在
# 当前壁纸属于主题机制时采纳主题壁纸——用户自选壁纸不会被启动覆盖;显式切换主题
# (applywallpaper=true)总是采纳新主题壁纸。想改主题自带壁纸 = 改主题 toml 的
# Wallpaper 字段(StyleEditor Variables 页可编辑)。
isthemewallpaper(path::AbstractString) =
    endswith(path, "defaultwallpaper.png") ||
        splitext(basename(path))[1] in keys(STYLES)

function applytheme!(; applywallpaper::Bool=false)
    applyallchrome!(isthemedark(MORESTYLE.Colors.ClearColor); force=true)
    if !isempty(MORESTYLE.Variables.Wallpaper)
        wp = MORESTYLE.Variables.Wallpaper
        ispath(wp) || (wp = joinpath(ENV["QInsControlAssets"], wp))
        if isfile(wp)
            # 每个可应用壁纸的窗口槽位独立判定归属:主题机制壁纸(出厂默认图/与主题
            # 同名/未设置)随主题换装到所有窗口;用户自选壁纸仅在显式切换主题时被换装
            for f in fieldnames(OptBGImage)
                slot = getproperty(CONF.BGImage, f)
                applywallpaper || isempty(slot.path) || isthemewallpaper(slot.path) || continue
                slot.path = wp
                slot.use = true
            end
        end
    end
    return
end


let
    ustyle::UnionStyle = UnionStyle()
    style_name::String = ""
    nmerr::Bool = false
    selected_style::String = ""
    showmorestyle::Bool = false
    windows::Vector{String} = [
        "Main", "Circuit", "Instruments", "Registration",
        "FileTree", "FileViewer", "Formatter", "Console", "Logger", "Preferences", "AIAssistant"
    ]
    global function StyleEditor()
        ws = CImGui.GetWindowWidth()
        styledir = CONF.Style.dir
        CImGui.PushItemWidth(ws / 2)
        inputstyledir = @c InputTextRSZ("##Style-dir", &styledir)
        CImGui.SameLine()
        CImGui.PopItemWidth()
        selectstyledir = CImGui.Button(MORESTYLE.Icons.SelectPath * "##Style-path")
        selectstyledir && (styledir = pick_folder(abspath(styledir)))
        if inputstyledir || selectstyledir
            if isfile(styledir)
                CONF.Style.dir = styledir
            else
                CImGui.SameLine()
                CImGui.TextColored((1.000, 0.000, 0.000, 1.000), "path does not exist!!!")
            end
        end
        if CImGui.Button(MORESTYLE.Icons.SaveButton * " Save to File  ")
            if rstrip(style_name, ' ') != ""
                ustyle.imguistyle = IMGUISTYLE
                STYLES[style_name] = deepcopy(ustyle) #deepcopy 断开别名:直接存 let 单例会让多个主题名共享同一对象,互相污染
                ustyle.morestyle.Variables.ImGuiScale = CImGui.GetWindowDpiScale()
                @trycatch mlstr("saving styles failed!!!") begin
                    to_toml(joinpath(CONF.Style.dir, "$style_name.toml"), ustyle)
                end
                nmerr = false
            else
                nmerr = true
            end
        end
        bw = CImGui.GetItemRectSize().x
        CImGui.SameLine()
        hinttext = nmerr ? "Illegal Name" : "Style Name"
        CImGui.PushStyleColor(
            CImGui.ImGuiCol_TextDisabled,
            nmerr ? MORESTYLE.Colors.ErrorText : CImGui.c_get(IMGUISTYLE.Colors, CImGui.ImGuiCol_TextDisabled)
        )
        CImGui.PushItemWidth(ws / 2 - bw - unsafe_load(IMGUISTYLE.ItemSpacing.x))
        @c InputTextWithHintRSZ("##Input Style Name", hinttext, &style_name)
        CImGui.PopItemWidth()
        CImGui.PopStyleColor()
        CImGui.SameLine()
        CImGui.Button(MORESTYLE.Icons.Delete) && CImGui.OpenPopup("##if delete style")
        CImGui.SameLine()
        ShowHelpMarker(mlstr("This operation will delete the selected IMGUISTYLE. Please be careful!"))
        if YesNoDialog("##if delete style", mlstr("confirm delete?"), CImGui.ImGuiWindowFlags_AlwaysAutoResize)
            delete!(STYLES, selected_style)
            Base.Filesystem.rm(joinpath(CONF.Style.dir, "$selected_style.toml"), force=true)
            selected_style = ""
        end

        CImGui.PushItemWidth(ws / 2)
        if selected_style == "" && haskey(STYLES, CONF.Style.default)
            selected_style = CONF.Style.default
            ustyle = STYLES[selected_style]
            setimguistyleref!(ustyle.imguistyle)
        end
        if @c ComboS("##Style Selecting", &selected_style, keys(STYLES))
            if selected_style != ""
                ustyle = STYLES[selected_style]
                style_name = selected_style
                loadstyle(ustyle)
                setimguistyleref!(ustyle.imguistyle)
                scale = CImGui.GetWindowDpiScale()
                IMGUISTYLE.FontScaleDpi = scale
                ImGuiStyle_ScaleAllSizes(IMGUISTYLE, scale / MORESTYLE.Variables.ImGuiScale)
                applytheme!(; applywallpaper=true)
            end
        end
        CImGui.PopItemWidth()
        CImGui.SameLine()
        CImGui.Button(mlstr("Set as default")) && (selected_style == "" || (CONF.Style.default = selected_style))
        CImGui.SameLine()
        CImGui.Button(stcstr(MORESTYLE.Icons.InstrumentsManualRef, "##reloading")) && loadstyles()
        CImGui.SameLine()
        CImGui.Text(mlstr("Style"))
        if CImGui.BeginTabBar("Style Editor")
            if CImGui.BeginTabItem(mlstr("ImGui Style"))
                CImGui.BeginChild("ImGui Style")
                CImGui.ShowStyleEditor(IMGUISTYLE_REF[])
                CImGui.EndChild()
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("ImNodes Style"))
                CImGui.BeginChild("ImNodes Style")
                ShowStyleEditor(ustyle.imnodesstyle)
                CImGui.EndChild()
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("More Style"))
                CImGui.BeginChild("More Style")
                ShowStyleEditor(ustyle.morestyle)
                CImGui.EndChild()
                CImGui.EndTabItem()
            end
            if CImGui.BeginTabItem(mlstr("Wallpapers"))
                if CImGui.BeginTabBar("Wallpapers")
                    if CImGui.BeginTabItem(mlstr("Select Wallpapers"))
                        CImGui.BeginChild("Wallpapers")
                        for (i, fnm) in enumerate(fieldnames(OptBGImage))
                            CImGui.PushID(i)
                            bg = getproperty(CONF.BGImage, fnm)
                            bgpath = bg.path
                            CImGui.PushItemWidth(ws / 2)
                            inputbgpath = @c InputTextRSZ("##BGImage-path", &bgpath)
                            CImGui.PopItemWidth()
                            CImGui.SameLine()
                            selectbgpath = CImGui.Button(stcstr(MORESTYLE.Icons.SelectPath, "##BGImage-path"))
                            selectbgpath && (bgpath = pick_file(abspath(bgpath); filterlist="png,jpg,jpeg,tif,bmp;gif"))
                            CImGui.SameLine()
                            if @c CImGui.Checkbox("##useall", &bg.use)
                                bg.use ? createimage(bgpath; showsize=CONF.Basic.windowsize) : destroyimage!(bgpath)
                            end
                            CImGui.SameLine()
                            CImGui.Text(windows[i])
                            # 恢复该窗口的主题壁纸(用户自选壁纸可随时一键还原)
                            CImGui.SameLine()
                            resettheme = CImGui.Button(MORESTYLE.Icons.InstrumentsManualRef)
                            ItemTooltip(mlstr("恢复主题壁纸"))
                            if resettheme && !isempty(MORESTYLE.Variables.Wallpaper)
                                wp = MORESTYLE.Variables.Wallpaper
                                ispath(wp) || (wp = joinpath(ENV["QInsControlAssets"], wp))
                                isfile(wp) && (bg.path = wp; bg.use = true)
                            end
                            if inputbgpath || selectbgpath
                                if fnm != :main && bgpath == ""
                                    destroyimage!(bg.path)
                                    bg.path = bgpath
                                elseif isfile(bgpath)
                                    destroyimage!(bg.path)
                                    bg.path = bgpath
                                    createimage(bgpath; showsize=CONF.Basic.windowsize)
                                else
                                    CImGui.SameLine()
                                    CImGui.TextColored(MORESTYLE.Colors.ErrorText, mlstr("path does not exist!!!"))
                                end
                            end
                            if bg.use
                                @c CImGui.DragInt(mlstr("Rate"), &bg.rate, 1, 1, 120, "%d", CImGui.ImGuiSliderFlags_AlwaysClamp)
                            end
                            CImGui.PopID()
                        end
                        CImGui.EndChild()
                        CImGui.EndTabItem()
                    end
            if CImGui.BeginTabItem(stcstr(mlstr("Theme Wallpaper"), "###themewallpaper"))
                CImGui.BeginChild("Theme Wallpaper")
                # 编辑目标:StyleEditor 选中的主题(未选则当前默认主题);换目标时读取
                # 主题 toml 的 [wallpaper] 参数(无则公式派生),预览永远由参数生成
                target = selected_style == "" ? CONF.Style.default : selected_style
                WALLDESIGNER.theme != target && derivewallpaperparams!(target)
                CImGui.Text(stcstr(mlstr("Theme"), ": ", target))
                # 参数快照变化即重新生成预览(320×180,毫秒级)
                key = (copy(WALLDESIGNER.c1), copy(WALLDESIGNER.c2), copy(WALLDESIGNER.glowc),
                    WALLDESIGNER.glows, WALLDESIGNER.glowr, copy(WALLDESIGNER.center))
                if WALLDESIGNER.key != key
                    img = theme_wallpaper_image(WALLPREVIEWW, WALLPREVIEWH, WALLDESIGNER.c1, WALLDESIGNER.c2;
                        glow_center=(WALLDESIGNER.center[1], WALLDESIGNER.center[2]),
                        glow_color=WALLDESIGNER.glowc, glow_strength=WALLDESIGNER.glows,
                        glow_radius=WALLDESIGNER.glowr,
                        winbg=ustyle.imguistyle.Colors.WindowBg)
                    teximg = collect(transpose(img))
                    WALLPREVIEW[] === nothing &&
                        (WALLPREVIEW[] = CImGui.create_image_texture(WALLPREVIEWW, WALLPREVIEWH))
                    CImGui.update_image_texture(WALLPREVIEW[], teximg, WALLPREVIEWW, WALLPREVIEWH)
                    WALLDESIGNER.key = key
                end
                availw = CImGui.GetContentRegionAvail().x
                CImGui.Image(WALLPREVIEW[], (availw, availw * WALLPREVIEWH / WALLPREVIEWW))
                CImGui.ColorEdit4(stcstr(mlstr("gradient start"), "##wallc1"), WALLDESIGNER.c1)
                CImGui.ColorEdit4(stcstr(mlstr("gradient end"), "##wallc2"), WALLDESIGNER.c2)
                CImGui.ColorEdit4(stcstr(mlstr("glow color"), "##wallglowc"), WALLDESIGNER.glowc)
                @c CImGui.DragFloat(
                    mlstr("glow strength"), &WALLDESIGNER.glows,
                    0.01, 0, 1, "%.2f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                @c CImGui.DragFloat(
                    mlstr("glow radius"), &WALLDESIGNER.glowr,
                    0.01, 0.2, 1, "%.2f", CImGui.ImGuiSliderFlags_AlwaysClamp
                )
                CImGui.DragFloat2(mlstr("glow center"), WALLDESIGNER.center, 0.005, 0, 1, "%.2f")
                CImGui.Button(mlstr("Reset")) && derivewallpaperparams!(target)
                CImGui.SameLine()
                CImGui.Button(mlstr("恢复主题壁纸")) && applytheme!(; applywallpaper=true)
                CImGui.SameLine()
                CImGui.Button(stcstr(MORESTYLE.Icons.SaveButton, " ", mlstr("Save"))) && savewallpaperpng!(target)
                CImGui.EndChild()
                CImGui.EndTabItem()
            end
            CImGui.EndTabBar()
                end
                CImGui.EndTabItem()
            end
            CImGui.EndTabBar()
        end
    end
end