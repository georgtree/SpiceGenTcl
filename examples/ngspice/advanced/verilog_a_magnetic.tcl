# source main file
lappend auto_path ../../
package require SpiceGenTcl
package require ticklecharts
# import class names to current namespace
namespace import ::SpiceGenTcl::*
importNgspice

# docs-begin core-definition-verilog-a
# docs-begin core-definition-name-verilog-a
oo::class create Core {
# docs-end core-definition-name-verilog-a
    # docs-begin core-definition-superclass-verilog-a
    superclass Device
    # docs-end core-definition-superclass-verilog-a
    # docs-begin core-definition-constructor-line-verilog-a
    constructor {args} {
        # docs-end core-definition-constructor-line-verilog-a
        # docs-begin core-definition-constructor-args-verilog-a
        set arguments [argparse -inline -pfirst -helplevel 1 -help {} {
            {-model= -required -help {Model of the core}}
            {-len= -default 0.1 -help {Length of the core}}
            {-area= -default 1 -help {Cross-section area of the core}}
            {name -help {Name of the device without first-letter designator}}
            {p -help {Name of node connected to positive pin}}
            {n -help {Name of node connected to negative pin}}
        }]
        # docs-end core-definition-constructor-args-verilog-a
        # docs-begin core-definition-constructor-args-build-verilog-a
        lappend params [list -posnocheck model [dict get $arguments model]]
        dict for {paramName value} $arguments {
            if {$paramName ni {model name p n}} {
                if {[lindex $value 0] eq {-eq}} {
                    lappend params [list -eq $paramName [lindex $value 1]]
                } else {
                    lappend params [list $paramName $value]
                }
            }
        }
        # docs-end core-definition-constructor-args-build-verilog-a
        # docs-begin core-definition-constructor-next-verilog-a
        next n[dict get $arguments name] [list [list p [dict get $arguments p]] [list n [dict get $arguments n]]]\
                $params
        # docs-end core-definition-constructor-next-verilog-a
    }
}
# docs-end core-definition-verilog-a

# docs-begin core-model-verilog-a
oo::class create CoreModel {
    superclass Model
    constructor {args} {
        # docs-begin core-model-args-verilog-a
        next {*}[my ArgsPreprocess {ms a k alpha c} {name type} type {*}[linsert $args 1 coreja]]
        # docs-end core-model-args-verilog-a
    }
}
# docs-end core-model-verilog-a

oo::class create Gap {
    superclass Device
    constructor {args} {
        set arguments [argparse -inline -pfirst -helplevel 1 -help {} {
            {-model= -required -help {Model of the gap}}
            {-len= -required -help {Length of the gap}}
            {-area= -required -help {Cross-section area of the gap}}
            {name -help {Name of the device without first-letter designator}}
            {p -help {Name of node connected to positive pin}}
            {n -help {Name of node connected to negative pin}}
        }]
        lappend params [list -posnocheck model [dict get $arguments model]]
        dict for {paramName value} $arguments {
            if {$paramName ni {model name p n}} {
                if {[lindex $value 0] eq {-eq}} {
                    lappend params [list -eq $paramName [lindex $value 1]]
                } else {
                    lappend params [list $paramName $value]
                }
            }
        }
        next n[dict get $arguments name] [list [list p [dict get $arguments p]] [list n [dict get $arguments n]]]\
                $params
    }
}

oo::class create GapModel {
    superclass Model
    constructor {args} {
        argparse -helplevel 1 -help {} {
            {name -help {Name of the model}}
        }
        next $name gap
    }
}

oo::class create Winding {
    superclass Device
    constructor {args} {
        set arguments [argparse -inline -pfirst -help {} {
            {-model= -required -help {Model of the gap}}
            {-turns= -required -help {Number of turns}}
            {name -help {Name of the device without first-letter designator}}
            {e1 -help {Name of node connected to first electrical pin}}
            {e2 -help {Name of node connected to second electrical pin}}
            {m1 -help {Name of node connected to first magnetic pin}}
            {m2 -help {Name of node connected to second magnetic pin}}
        }]
        lappend params [list -posnocheck model [dict get $arguments model]]
        dict for {paramName value} $arguments {
            if {$paramName ni {model name e1 e2 m1 m2}} {
                if {[lindex $value 0] eq {-eq}} {
                    lappend params [list -eq $paramName [lindex $value 1]]
                } else {
                    lappend params [list $paramName $value]
                }
            }
        }
        next n[dict get $arguments name] [list [list e1 [dict get $arguments e1]] [list e2 [dict get $arguments e2]]\
                                                  [list m1 [dict get $arguments m1]]\
                                                  [list m2 [dict get $arguments m2]]] $params
    }
}

oo::class create WindingModel {
    superclass Model
    constructor {args} {
        argparse -helplevel 1 -help {} {
            {name -help {Name of the model}}
        }
        next {*}[my ArgsPreprocess r {name type} type {*}[linsert $args 1 winding]]
    }
}
set dir [file dirname [file normalize [info script]]]
set control ".control
pre_osdi [file join $dir verilog_a core.osdi]
pre_osdi [file join $dir verilog_a gap.osdi]
pre_osdi [file join $dir verilog_a winding.osdi]
.endc"
set osdiInclude [RawString new $control]
# docs-begin core-inst-verilog-a
set core1 [Core new c1 mi m1 -model coremodel -len 60m -area 4u]
# docs-end core-inst-verilog-a
set phCore [Vdc new phmeas m mi -dc 0]
set core2 [Core new c2 m m2a -model coremodel -len 20m -area 8u]
set core3 [Core new c3 m m3a -model coremodel -len 60m -area 4u]
# docs-begin core-model-inst-verilog-a
set coreModel [CoreModel new coremodel -ms 1.7meg -a 1100 -k 2000 -alpha 1.6m -c 0.2]
# docs-end core-model-inst-verilog-a
set gap1 [Gap new g1 m2a m2b -model gapmodel -len 0.4m -area 8u]
set gap2 [Gap new g2 m 0 -model gapmodel -len 20m -area 80u]
set gapModel [GapModel new gapmodel]
set wind1 [Winding new w1 e1 0 m1 0 -model windmodel -turns 200]
set wind2 [Winding new w2 e2 0 m2b 0 -model windmodel -turns 200]
set wind3a [Winding new w3a e3 0 m3a m3b -model windmodel -turns 100]
set wind3b [Winding new w3b e4 0 m3b 0 -model windmodel -turns 10]
set windModel [WindingModel new windmodel]
set vsin [Vsin new si 0 vs -freq 1k -va 1 -v0 0.0]
set vpwl [Vpwl new i vr 0 -seq {0 0 0.3m 15 7m 2}]
set vin [B new in vi 0 -v {v(vs)*v(vr)}]
set r1 [R new 1 vi e1 -r 2]
set r2 [R new 2 e2 0 -r 2]
set r3a [R new 3a e3 0 -r 2]
set r3b [R new 3b e4 0 -r 2]
set circuit [Circuit new transformer]
set tran [Tran new -name sineResp -tstop 6.75m -tstep 0.01m]
$circuit add $core1 $phCore $core2 $core3 $gap1 $gap2 $wind1 $wind2 $wind3a $wind3b $vsin $vpwl $vin $r1 $r2 $r3a $r3b
$circuit add $coreModel $gapModel $windModel
$circuit add $tran
$circuit add $osdiInclude
if {[catch {set simulator [Shared new batch1]}]} {
    set simulator [Batch new batch1]
}
$circuit configure -simulator $simulator
$circuit runAndRead
set data [$circuit getDataDict]
foreach time [dict get $data time] m [dict get $data v(m)] m1 [dict get $data v(m1)] ph1 [dict get $data i(vphmeas)] {
    lappend timeMmf [list $time [expr {($m-$m1)}]]
    lappend timePh1 [list $time [expr {$ph1}]]
    lappend hb [list [expr {($m-$m1)/60e-3}] [expr {$ph1/4e-6}]]
}

# plot results with ticklecharts
set chart [ticklecharts::chart new]
$chart Xaxis -name {H, A (A t)} -minorTick {show True}  -type value -splitLine {show True}
$chart Yaxis -name {B, T} -minorTick {show True}  -type value -splitLine {show True} -min -2 -max 2
$chart SetOptions -title {} -tooltip {} -animation False -legend {} -toolbox {feature {dataZoom {yAxisIndex none}}}\
        -grid {left 10% right 15%}
$chart Add lineSeries -data $hb -showAllSymbol nothing -name fitted -symbolSize 4
set fbasename [file rootname [file tail [info script]]]
set chartDir [file normalize [file join [file dirname [info script]] .. .. ..\
        docs assets charts ngspice]]
file mkdir $chartDir
$chart Render -outfile [file join $chartDir $fbasename.html] -width 800px -height 500px
