for T in [
    :SweepQuantity, :SetQuantity, :ReadQuantity, :InstrBuffer, :InstrBufferViewer,
    :CodeBlock, :StrideCodeBlock, :SweepBlock, :SettingBlock, :ReadingBlock,
    :WriteBlock, :QueryBlock, :ReadBlock, :FeedbackBlock,
    :Node, :ResizeGrip, :ImagePin, :ImageRegion, :SampleHolderNode, :NodeEditor, :DAQTask,
    :(Tree{DAQTask}), :(Tree{DataPlot}),
    :QPlot, :DataSeries, :DataPicker, :DataPlot,
    :InstrAlias,
    :ImNodesStyle, :MoreStyleVariable, :MoreStyleColor, :MoreStyleIcon, :MoreStyle, :UnionStyle
]
    JLD2T = Symbol(:JLD2, T)
    eval(quote
        struct $JLD2T
            fieldnames_dict::Dict
        end
        JLD2.writeas(::Type{$T}) = $JLD2T
        JLD2.wconvert(::Type{$JLD2T}, obj::$T) = $JLD2T(Dict(fdnm => getproperty(obj, fdnm) for fdnm in fieldnames($T)))
        function JLD2.rconvert(::Type{$T}, jld2obj::$JLD2T)
            obj = $T()
            fdnms = fieldnames($T)
            for fdnm in keys(jld2obj.fieldnames_dict)
                fdnm in fdnms && setproperty!(obj, fdnm, convert(fieldtype($T, fdnm), jld2obj.fieldnames_dict[fdnm]))
            end
            obj
        end
    end)
end

#OrderedDict 是外部容器的裸结构体,字段布局随 OrderedCollections 版本变(1.8:slots/keys/
#vals/ndel/maxprobe/dirty → 2.0:另加 live/firstlive/lastlive),裸落盘等于把当时的字段
#布局写死进文件,包一升级旧文件就读不出(实测 2.0 升级即坏)。与上面的 JLD2T 包装同理:
#落盘改走与包内部布局无关的 Pair 列表稳定形态(顺序保留),此后包内部再怎么改也不影响
#数据文件。旧版 OC 写出的历史文件用 scripts/migrate_jld2_ordereddict.jl 一次性迁移
struct JLD2OrderedDict{K,V}
    pairs::Vector{Pair{K,V}}
end
JLD2.writeas(::Type{OrderedDict{K,V}}) where {K,V} = JLD2OrderedDict{K,V}
JLD2.wconvert(::Type{<:JLD2OrderedDict}, d::OrderedDict{K,V}) where {K,V} =
    JLD2OrderedDict{K,V}(collect(d))
function JLD2.rconvert(::Type{<:OrderedDict}, j::JLD2OrderedDict{K,V}) where {K,V}
    d = OrderedDict{K,V}()
    for p in j.pairs
        d[p.first] = p.second
    end
    return d
end