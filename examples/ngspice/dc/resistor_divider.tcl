package require SpiceGenTcl
package require ticklecharts
namespace import ::SpiceGenTcl::*
importNgspice

# create top-level circuit
set circuit [Circuit new {voltage divider netlist}]
# add elements to circuit
$circuit add [Vdc new 1 in 0 -dc 1]
$circuit add [R new 1 in out -r 1e3]
$circuit add [R new 2 out 0 -r 2e3]
$circuit add [Dc new -src v1 -start 0 -stop 5 -incr 0.1]
#set simulator with default
set simulator [Batch new {batch1}]
# attach simulator object to circuit
$circuit configure -simulator $simulator
# run circuit, read log and data
$circuit runAndRead
# get data object
set data [$circuit getDataDict]
set axis [dict get $data v(in)]
set trace [dict get $data v(out)]

# plot results with ticklecharts
foreach x $axis y $trace {
    set x [format %.3f $x]
    set y [format %.3f $y]
    lappend xydata [list $x $y]
}

set chart [ticklecharts::chart new]
$chart Xaxis -name {v(in), V} -minorTick {show True} -min 0 -max 5 -type value -splitLine {show True}
$chart Yaxis -name {v(out), V} -minorTick {show True} -min 0 -max 3.5 -type value -splitLine {show True}
$chart SetOptions -title {} -tooltip {trigger axis} -animation False
$chart Add lineSeries -data $xydata -showAllSymbol nothing
set fbasename [file rootname [file tail [info script]]]

set chartDir [file normalize [file join [file dirname [info script]] .. .. ..\
        docs assets charts ngspice]]
file mkdir $chartDir
$chart Render -outfile [file join $chartDir $fbasename.html] -width 800px -height 500px
