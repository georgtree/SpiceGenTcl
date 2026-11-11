# example is from Ngspice example folder (/examples/p-to-n-examples/switch-oscillators.cir)
package require rbc::vector
package require SpiceGenTcl
package require ticklecharts
package require math::linearalgebra
namespace import ::math::linearalgebra::transpose
namespace import rbc::vector
namespace import ::SpiceGenTcl::*
importNgspice

### create class that represents inverter subcircuit
# docs-begin inverter-creation-switch-oscillator
oo::class create Inverter {
    superclass Subcircuit
    constructor {} {
        # define external pins of subcircuit
        set pins {in out vdd dgnd}
        # define input parameters of subcircuit
        set params {}
        # add elements to subcircuit definition
        my add [C new l out dgnd -c 0.1e-12] [C new 2 out vdd -c 0.1e-12]
        my add [VSwitch new p out vdd vdd in -model swswitch] [VSwitch new n out dgnd in dgnd -model switchn]
        # pass name, list of pins and list of parameters to Subcircuit constructor
        next inverter $pins $params
    }
}

# create subcircuit definition instance
set inverter [Inverter new]
# docs-end inverter-creation-switch-oscillator

### create top-level circuit
# docs-begin circuit-creation-switch-oscillator
set circuit [Circuit new {switch_oscillator}]
# add elements to circuit
$circuit add [Tran new -tstep 50e-12 -tstop 40e-9]
$circuit add [Options new {{method gear} {maxord 3}}]
$circuit add [RawString new {.ic v(osc_out)=0.25}]
$circuit add $inverter
$circuit add [Vdc new dd vdd2 0 -dc 3]
$circuit add [Vdc new measure vdd2 vdd -dc 0]
$circuit add [C new vdd vdd 0 -c 1e-18]
# docs-end circuit-creation-switch-oscillator

# add multiple inverters in the cycle
# docs-begin chain-add-switch-oscillator
for {set i 1} {$i<16} {incr i} {
    set ip1 [+ $i 1]
    lappend invsList [SubcircuitInstanceAuto new $inverter x$ip1 "n$i n$ip1 vdd 0"]
}
$circuit add {*}$invsList
# docs-end chain-add-switch-oscillator
# docs-begin rest-add-switch-oscillator
$circuit add [SubcircuitInstanceAuto new $inverter x18 {osc_out n1 vdd 0}]
$circuit add [SubcircuitInstanceAuto new $inverter x19 {n16 osc_out vdd 0}]
$circuit add [VSwitchModel new swswitch -vt 1 -vh 0.1 -ron 1e3 -roff 1e12]
$circuit add [VSwitchModel new switchn -vt 1 -vh 0.1 -ron 1e3 -roff 1e12]
# docs-end rest-add-switch-oscillator

### set simulator with default temporary directory
# docs-begin simulation-switch-oscillator
if {[catch {set simulator [Shared new shared1]}]} {
    set simulator [Batch new batch1]
}
# attach simulator object to circuit
$circuit configure -simulator $simulator
# run circuit, read log and data
$circuit runAndRead -vector
# get data object
set data [$circuit getDataDict]
set time [dict get $data time]
set vout [dict get $data v(osc_out)]
set imeas [dict get $data i(vmeasure)]
set timeVout [transpose [list [$time index :] [$vout index :]]]
set timeImeas  [transpose [list [$time index :] [$imeas index :]]]
# docs-end simulation-switch-oscillator

### plot results with ticklecharts
# docs-begin plot-ticklecharts-switch-oscillator
# chart for output voltage
set numberFormat [ticklecharts::jsfunc new {
    function (value) {
        return Number(value).toPrecision(3);
    }
}]
set chartVout [ticklecharts::chart new]
$chartVout Xaxis -name {time, s} -minorTick {show True} -type value -splitLine {show True}
$chartVout Yaxis -name {Output voltage, V} -minorTick {show True} -type value -splitLine {show True}
$chartVout SetOptions -title {} -tooltip [list trigger axis valueFormatter $numberFormat] -animation False\
        -toolbox {feature {dataZoom {yAxisIndex none}}}
$chartVout Add lineSeries -data $timeVout -showAllSymbol nothing -symbolSize 0 -name v(osc_out)
# chart for measured current
set chartImeas [ticklecharts::chart new]
$chartImeas Xaxis -name {time, s} -minorTick {show True} -type value -splitLine {show True}
$chartImeas Yaxis -name {Current, I} -minorTick {show True} -type value -splitLine {show True}
$chartImeas SetOptions -title {} -tooltip [list trigger axis valueFormatter $numberFormat] -animation False\
        -toolbox {feature {dataZoom {yAxisIndex none}}}
$chartImeas Add lineSeries -data $timeImeas -showAllSymbol nothing -symbolSize 0 -name i(vmeasure)
# create multiplot
set layout [ticklecharts::Gridlayout new]
$layout Add $chartVout -bottom 5% -height 40% -width 80%
$layout Add $chartImeas -bottom 55% -height 40% -width 80%
set fbasename [file rootname [file tail [info script]]]
set chartDir [file normalize [file join [file dirname [info script]] .. .. ..\
        docs assets charts ngspice]]
file mkdir $chartDir
$layout Render -outfile [file join $chartDir $fbasename.html] -width 800px -height 500px\
        -divid $fbasename -jschartvar chart_$fbasename -jsvar option_$fbasename
# docs-end plot-ticklecharts-switch-oscillator

### plot results with rbc
# docs-begin plot-rbc-switch-oscillator
if {![catch {package require rbc::graphtoolbar}]} {

    set currentDir [file dirname [file normalize [info script]]]
    source [file join $currentDir .. .. common.tcl]

    set graphVout [rbc::graphtoolbar .gVout -width 700 -height 400 -type graph -controlmode context -zoom -crosshairs\
                       -crosshairsmode closest  -pan -zoomwheel]
    set graphImeas [rbc::graphtoolbar .gImeas -width 700 -height 400 -type graph -controlmode context -zoom -crosshairs\
                       -crosshairsmode closest  -pan -zoomwheel]
    $graphVout graph grid on
    $graphVout graph axis configure x -title {time, s}
    $graphVout graph axis configure y -title {Output voltage, V}
    $graphVout graph element create vout -x $time -y $vout -symbol {} -label v(osc_out) -color [lindex $colors 0]\
            -linewidth 2
    $graphImeas graph grid on
    $graphImeas graph axis configure x -title {time, s}
    $graphImeas graph axis configure y -title {Current, I}
    $graphImeas graph element create imeas -x $time -y $imeas -symbol {} -label i(vmeasure) -color [lindex $colors 1]\
            -linewidth 2

    # add bindings for axes synchronization
    dict set ::axesStates [$graphVout subwidget graph] x [$graphVout graph axis limits x]
    dict set ::axesStates [$graphImeas subwidget graph] x [$graphImeas graph axis limits x]
    bind [$graphVout subwidget graph] <<RbcAxisLimitsChanged>> [list syncAxes %W %d x [$graphImeas subwidget graph] x]
    bind [$graphImeas subwidget graph] <<RbcAxisLimitsChanged>> [list syncAxes %W %d x [$graphVout subwidget graph] x]

    grid $graphVout -row 0 -sticky nsew
    grid $graphImeas -row 1 -sticky nsew
    grid columnconfigure . 0 -weight 1
    grid rowconfigure . 0 -weight 1
    grid rowconfigure . 1 -weight 1
    $graphVout graph svg output\
            [file normalize [file join .. .. .. docs assets img svg_charts ngspice ${fbasename}_vout.svg]]
    $graphImeas graph svg output\
            [file normalize [file join .. .. .. docs assets img svg_charts ngspice ${fbasename}_imeas.svg]]
}
# docs-end plot-rbc-switch-oscillator
