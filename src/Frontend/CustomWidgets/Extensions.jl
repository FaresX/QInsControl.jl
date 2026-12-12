CImGui.PushStyleColor(idx, col::Vector) = CImGui.PushStyleColor(idx, CImGui.ImVec4(col...))
CImGui.PushStyleVar(idx, val::Vector) = CImGui.PushStyleVar(idx, CImGui.ImVec2(val...))
CImGui.BeginChild(str_id, size::Vector, child_flags=0, window_flags=0) = CImGui.BeginChild(str_id, CImGui.ImVec2(size...), child_flags, window_flags)
CImGui.SetCursorPos(x, y) = CImGui.SetCursorPos(CImGui.ImVec2(x, y))
CImGui.SetCursorPos(local_pos::Vector) = CImGui.SetCursorPos(CImGui.ImVec2(local_pos...))
CImGui.SetCursorScreenPos(x, y) = CImGui.SetCursorScreenPos(CImGui.ImVec2(x, y))
CImGui.SetCursorScreenPos(pos::Vector) = CImGui.SetCursorScreenPos(CImGui.ImVec2(pos...))
CImGui.SetNextWindowSize(size::Vector, cond=0) = CImGui.SetNextWindowSize(CImGui.ImVec2(size...), cond)
CImGui.ColorConvertFloat4ToU32(in) = CImGui.ColorConvertFloat4ToU32(CImGui.ImVec4(in...))
CImGui.TextColored(col::Vector, fmt) = CImGui.TextColored(CImGui.ImVec4(col...), fmt)
CImGui.VSliderInt(label, size::Vector, v, v_min, v_max, format="%d", flags=0) = CImGui.VSliderInt(label, CImGui.ImVec2(size...), v, v_min, v_max, format, flags)
CImGui.Button(label, size::Vector) = CImGui.Button(label, CImGui.ImVec2(size...))
CImGui.ProgressBar(fraction, size_arg::Vector, overlay=C_NULL) = CImGui.ProgressBar(fraction, CImGui.ImVec2(size_arg...), overlay)

imtexid(id) = CImGui.ImTextureRef(CImGui.ImTextureID(id))
function CImGui.Image(
    tex_ref::CImGui.ImTextureRef,
    image_size::Union{ImVec2,NTuple{2},Vector},
    uv0::Union{ImVec2,NTuple{2},Vector}=[0, 0],
    uv1::Union{ImVec2,NTuple{2},Vector}=[1, 1]
)
    CImGui.Image(tex_ref, CImGui.ImVec2(image_size...), CImGui.ImVec2(uv0...), CImGui.ImVec2(uv1...))
end
function CImGui.ImageWithBg(
    tex_ref::CImGui.ImTextureRef,
    image_size::Union{ImVec2,NTuple{2},Vector},
    uv0::Union{ImVec2,NTuple{2},Vector}=[0, 0],
    uv1::Union{ImVec2,NTuple{2},Vector}=[1, 1],
    bg_col::Union{ImVec4,NTuple{4},Vector}=[1, 1, 1, 1],
    tint_col::Union{ImVec4,NTuple{4},Vector}=[0, 0, 0, 0]
)
    CImGui.ImageWithBg(
        tex_ref,
        CImGui.ImVec2(image_size...),
        CImGui.ImVec2(uv0...),
        CImGui.ImVec2(uv1...),
        CImGui.ImVec4(bg_col...),
        CImGui.ImVec4(tint_col...)
    )
end
function CImGui.ImageButton(
    str_id, tex_ref::CImGui.ImTextureRef,
    image_size::Union{NTuple{2},Vector},
    uv0::Union{ImVec2,NTuple{2},Vector}=[0, 0],
    uv1::Union{ImVec2,NTuple{2},Vector}=[1, 1],
    bg_col::Union{ImVec4,NTuple{4},Vector}=[0, 0, 0, 0],
    tint_col::Union{ImVec4,NTuple{4},Vector}=[1, 1, 1, 1]
)
    CImGui.ImageButton(
        str_id, tex_ref,
        CImGui.ImVec2(image_size...),
        CImGui.ImVec2(uv0...),
        CImGui.ImVec2(uv1...),
        CImGui.ImVec4(bg_col...),
        CImGui.ImVec4(tint_col...)
    )
end
function CImGui.AddText(
    self,
    pos::Union{ImVec2,NTuple{2},Vector},
    col::Union{ImVec4,NTuple{4},Vector},
    text_begin, text_end=C_NULL
)
    CImGui.AddText(self, CImGui.ImVec2(pos...), CImGui.ColorConvertFloat4ToU32(col), text_begin, text_end)
end
function CImGui.AddText(
    self, font, font_size,
    pos::Union{ImVec2,NTuple{2},Vector},
    col::Union{ImVec4,NTuple{4},Vector},
    text_begin, text_end=C_NULL, wrap_width=0.0, cpu_fine_clip_rect=C_NULL
)
    CImGui.AddText(
        self, font, font_size, CImGui.ImVec2(pos...), CImGui.ColorConvertFloat4ToU32(col),
        text_begin, text_end, wrap_width, cpu_fine_clip_rect
    )
end
function CImGui.AddImage(
    self, user_texture_id::CImGui.ImTextureRef,
    p_min::Union{ImVec2,NTuple{2},Vector},
    p_max::Union{ImVec2,NTuple{2},Vector},
    uv_min::Union{ImVec2,NTuple{2},Vector}=[0, 0],
    uv_max::Union{ImVec2,NTuple{2},Vector}=[1, 1],
    col::Union{ImVec4,NTuple{4},Vector}=[1, 1, 1, 1]
)
    CImGui.AddImage(
        self, user_texture_id, CImGui.ImVec2(p_min...), CImGui.ImVec2(p_max...),
        CImGui.ImVec2(uv_min...), CImGui.ImVec2(uv_max...), CImGui.ColorConvertFloat4ToU32(col)
    )
end
#Dear ImGui 1.93(CImGui v10)起 AddLine 不再给端点加 0.5px 偏移(描边默认居中),整数坐标的
#1px 线会各跨半个像素行而发虚;StrokeLegacy 即 1.93 之前的定位方式(端点 +0.5),控件外观保持不变。
#直接调 CImGui 原生签名(颜色为 ImU32)的调用点须自行传该 flag
function CImGui.AddLine(
    self,
    p1::Union{ImVec2,NTuple{2},Vector},
    p2::Union{ImVec2,NTuple{2},Vector},
    col::Union{ImVec4,NTuple{4},Vector},
    thickness=1.0, flags=0,
)
    CImGui.AddLine(
        self, CImGui.ImVec2(p1...), CImGui.ImVec2(p2...), CImGui.ColorConvertFloat4ToU32(col),
        thickness, flags | ImDrawFlags_StrokeLegacy
    )
end
function CImGui.AddRect(
    self,
    p_min::Union{ImVec2,NTuple{2},Vector},
    p_max::Union{ImVec2,NTuple{2},Vector},
    col::Union{ImVec4,NTuple{4},Vector},
    rounding=0.0, thickness=1.0, flags=0,
)
    CImGui.AddRect(
        self, CImGui.ImVec2(p_min...), CImGui.ImVec2(p_max...),
        CImGui.ColorConvertFloat4ToU32(col), rounding, thickness, flags
    )
end
function CImGui.AddRectFilled(
    self,
    p_min::Union{ImVec2,NTuple{2},Vector},
    p_max::Union{ImVec2,NTuple{2},Vector},
    col::Union{ImVec4,NTuple{4},Vector},
    rounding=0.0, flags=0
)
    CImGui.AddRectFilled(
        self, CImGui.ImVec2(p_min...), CImGui.ImVec2(p_max...),
        CImGui.ColorConvertFloat4ToU32(col), rounding, flags
    )
end
function CImGui.AddRectFilledMultiColor(
    self,
    p_min::Union{ImVec2,NTuple{2},Vector},
    p_max::Union{ImVec2,NTuple{2},Vector},
    col_upr_left::Union{ImVec4,NTuple{4},Vector},
    col_upr_right::Union{ImVec4,NTuple{4},Vector},
    col_bot_left::Union{ImVec4,NTuple{4},Vector},
    col_bot_right::Union{ImVec4,NTuple{4},Vector},
)
    CImGui.AddRectFilledMultiColor(
        self, CImGui.ImVec2(p_min...), CImGui.ImVec2(p_max...),
        CImGui.ColorConvertFloat4ToU32(col_upr_left), CImGui.ColorConvertFloat4ToU32(col_upr_right),
        CImGui.ColorConvertFloat4ToU32(col_bot_left), CImGui.ColorConvertFloat4ToU32(col_bot_right)
    )
end

"""
    gradientfill(dl, p_min, p_max, col1, col2; dir=:v)

线性渐变填充,`dir = :v`(col1→col2 自上而下)或 `:h`(自左向右)。
AddRectFilledMultiColor 不支持圆角,仅用于无圆角或被容器裁剪的区域;
`col1 == col2` 时退化为单色填充(主题用相同色即关闭渐变)。
"""
function gradientfill(dl, p_min, p_max, col1, col2; dir::Symbol = :v)
    col1 == col2 && (CImGui.AddRectFilled(dl, p_min, p_max, col1); return)
    if dir === :v
        CImGui.AddRectFilledMultiColor(dl, p_min, p_max, col1, col1, col2, col2)
    else
        CImGui.AddRectFilledMultiColor(dl, p_min, p_max, col1, col2, col1, col2)
    end
end
function CImGui.AddTriangle(
    self,
    p1::Union{ImVec2,NTuple{2},Vector},
    p2::Union{ImVec2,NTuple{2},Vector},
    p3::Union{ImVec2,NTuple{2},Vector},
    col::Union{ImVec4,NTuple{4},Vector},
    thickness=1.0
)
    CImGui.AddTriangle(
        self, CImGui.ImVec2(p1...), CImGui.ImVec2(p2...), CImGui.ImVec2(p3...),
        CImGui.ColorConvertFloat4ToU32(col), thickness
    )
end
function CImGui.AddTriangleFilled(
    self,
    p1::Union{ImVec2,NTuple{2},Vector},
    p2::Union{ImVec2,NTuple{2},Vector},
    p3::Union{ImVec2,NTuple{2},Vector},
    col::Union{ImVec4,NTuple{4},Vector}
)
    CImGui.AddTriangleFilled(
        self, CImGui.ImVec2(p1...), CImGui.ImVec2(p2...), CImGui.ImVec2(p3...),
        CImGui.ColorConvertFloat4ToU32(col)
    )
end
function CImGui.AddCircle(
    self,
    center::Union{ImVec2,NTuple{2},Vector},
    radius,
    col::Union{ImVec4,NTuple{4},Vector},
    num_segments=0, thickness=1.0
)
    CImGui.AddCircle(
        self, CImGui.ImVec2(center...), radius, CImGui.ColorConvertFloat4ToU32(col), num_segments, thickness
    )
end
function CImGui.AddCircleFilled(
    self,
    center::Union{ImVec2,NTuple{2},Vector},
    radius,
    col::Union{ImVec4,NTuple{4},Vector},
    num_segments=0
)
    CImGui.AddCircleFilled(self, CImGui.ImVec2(center...), radius, CImGui.ColorConvertFloat4ToU32(col), num_segments)
end
function CImGui.PathArcTo(self, center::Vector, radius, a_min, a_max, num_segments=0)
    CImGui.PathArcTo(self, CImGui.ImVec2(center...), radius, a_min, a_max, num_segments)
end

function destroytexture!(tex_ref::CImGui.ImTextureRef)
    extension_module = Base.get_extension(CImGui, :GlfwOpenGLBackend)
    haskey(extension_module.g_ImageTexture, tex_ref._TexID) && CImGui.destroy_image_texture(tex_ref)
end

function Base.iterate(v::ImVec2, state=1)
    if state == 1
        return v.x, 2
    elseif state == 2
        return v.y, 3
    else
        return nothing
    end
end
function Base.getindex(v::ImVec2, i)
    if i == 1
        return v.x
    elseif i == 2
        return v.y
    else
        throw(BoundsError(v, i))
    end
end
Base.length(::ImVec2) = 2
Base.convert(::Type{Vector{Cfloat}}, x::ImVec2) = collect(Cfloat, x)
function Base.iterate(v::ImVec4, state=1)
    if state == 1
        return v.x, 2
    elseif state == 2
        return v.y, 3
    elseif state == 3
        return v.z, 4
    elseif state == 4
        return v.w, 5
    else
        return nothing
    end
end
function Base.getindex(v::ImVec4, i)
    if i == 1
        return v.x
    elseif i == 2
        return v.y
    elseif i == 3
        return v.z
    elseif i == 4
        return v.w
    else
        throw(BoundsError(v, i))
    end
end
Base.length(::ImVec4) = 4
Base.convert(::Type{Vector{Cfloat}}, x::ImVec4) = collect(Cfloat, x)