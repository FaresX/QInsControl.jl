abstract type InstrConf end

@kwdef mutable struct BasicConf <: InstrConf
    icon::String = ICONS.ICON_MICROCHIP
    idn::String = "New Ins"
    cmdtype::String = "scpi"
    input_labels::Vector{String} = []
    output_labels::Vector{String} = []
end

@kwdef mutable struct QuantityConf <: InstrConf
    alias::String = "quantity"
    timeoutw::Cfloat = 3
    timeoutr::Cfloat = 3
    U::String = ""
    cmdheader::String = ""
    optkeys::Vector{String} = []
    optvalues::Vector{String} = []
    type::String = "set"
    separator::String = ""
    numread::Cint = 1
    help::String = ""
    #该量的数据列落盘类型,取值见 DAQTask.jl 的 DATATYPES。新字段一律用关键字构造,位置构造要求给全所有字段
    datatype::String = "Float64"
end

@kwdef mutable struct OneInstrConf
    conf::BasicConf = BasicConf()
    quantities::OrderedDict{String,QuantityConf} = OrderedDict{String,QuantityConf}() #默认值也走 convert,OrderedCollections 2.x 拒绝无序 Dict(空亦然),须直接构造
end

todict(cf::BasicConf) = Dict(string(fdnm) => getproperty(cf, fdnm) for fdnm in fieldnames(BasicConf))
todict(qtcf::QuantityConf) = Dict(string(fdnm) => getproperty(qtcf, fdnm) for fdnm in fieldnames(QuantityConf))
function todict(oneinscf::OneInstrConf)
    dict = Dict{String,Dict{String,Any}}("conf" => todict(oneinscf.conf))
    for (qt, qtcf) in oneinscf.quantities
        dict[qt] = todict(qtcf)
    end
    dict
end