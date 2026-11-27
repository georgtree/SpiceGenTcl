#  .|'''.|            ||                   ..|'''.|                   |''||''|         '||'
#  ||..  '  ... ...  ...    ....    ....  .|'     '    ....  .. ...      ||      ....   ||
#   ''|||.   ||'  ||  ||  .|   '' .|...|| ||    .... .|...||  ||  ||     ||    .|   ''  ||
# .     '||  ||    |  ||  ||      ||      '|.    ||  ||       ||  ||     ||    ||       ||
# |'....|'   ||...'  .||.  '|...'  '|...'  ''|...'|   '|...' .||. ||.   .||.    '|...' .||.
#            ||
#           ''''
# specElementsClassesCommon.tcl
# Describes common elements classes
#
# Copyright (c) 2024 George Yashin, georgtree@gmail.com
#
# MIT License
# See the file "LICENSE.txt" for information on usage and redistribution
# of this file, and for a DISCLAIMER OF ALL WARRANTIES.

namespace eval ::SpiceGenTcl {
    namespace eval Common::BasicDevices {
        namespace export Resistor R Capacitor C Inductor L SubcircuitInstance X SubcircuitInstanceAuto XAuto VSwitch\
                VSw CSwitch W
    }
    namespace eval Common::Sources {
        namespace export Vdc Idc Vac Iac Vpulse Ipulse Vsin Isin Vexp Iexp Vpwl Ipwl Vsffm Isffm Vccs G Vcvs E Cccs F\
                Ccvs H
    }
}

namespace eval ::SpiceGenTcl::Common::BasicDevices {

    oo::class create Resistor {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Resistor` that describes resistor.
            #  name - name of the device without first-letter designator R
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -r value - resistance value
            #  -m value - multiplier value, optional
            #  -temp value - device temperature, optional
            #  -tc1 value - linear thermal coefficient, optional
            #  -tc2 value - quadratic thermal coefficient, optional
            # Simple resistor:
            # ```
            # RXXXXXXX n+ n- <value> <m=val> <temp=val> <tc1=val> <tc2=val>
            # ```
            # Example of class initialization:
            # ```
            # Resistor new 1 netp netm -r 1e3 -tc1 1 -temp {-eq temp_amb}
            # ```
            # Synopsis: name np nm -r value ?-m value? ?-temp value? ?-tc1 value? ?-tc2 value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Resistor` that\
                                                                                describes resistor} {
                {-r= -required -help {Resistance value}}
                {-m= -help {Multiplier value}}
                {-temp= -help {Device temperature}}
                {-tc1= -help {Linear thermal coefficient}}
                {-tc2= -help {Quadratic thermal coefficient}}
                {name -help {Name of the device without first-letter designator R}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set rVal [dict get $arguments r]
            if {([llength $rVal]>1) && ([lindex $rVal 0] eq {-eq})} {
                lappend params [list -poseq r [lindex $rVal 1]]
            } else {
                lappend params [list -pos r $rVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {r name np nm}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next r[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for Resistor class
    oo::class create R {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Resistor
    }

    oo::class create Capacitor {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Capacitor` that describes capacitor.
            #  name - name of the device without first-letter designator C
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -c value - capacitance value
            #  -m value - multiplier value, optional
            #  -temp value - device temperature, optional, optional
            #  -tc1 value - linear thermal coefficient, optional
            #  -tc2 value - quadratic thermal coefficient, optional
            #  -ic value - initial condition, optional
            # Simple capacitor:
            # ```
            # CXXXXXXX n+ n- <value> <m=val> <temp=val> <tc1=val> <tc2=val>
            # ```
            # Example of class initialization:
            # ```
            # Capacitor new 1 netp netm -c 1e3 -tc1 1 -temp {-eq temp_amb}
            # ```
            # Synopsis: name np nm -c value ?-m value? ?-temp value? ?-tc1 value? ?-tc2 value? ?-ic value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Capacitor` that describes\
                                                                   capacitor} {
                {-c= -required -help {Capacitance value}}
                {-m= -help {Multiplier value}}
                {-temp= -help {Device temperature}}
                {-tc1= -help {Linear thermal coefficient}}
                {-tc2= -help {Quadratic thermal coefficient}}
                {-ic= -help {Initial condition} }
                {name -help {Name of the device without first-letter designator C}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set cVal [dict get $arguments c]
            if {([llength $cVal]>1) && ([lindex $cVal 0] eq {-eq})} {
                lappend params [list -poseq c [lindex $cVal 1]]
            } else {
                lappend params [list -pos c $cVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {c name np nm}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next c[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for Capacitor class
    oo::class create C {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Capacitor
    }

    oo::class create Inductor {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Inductor` that describes inductor.
            #  name - name of the device without first-letter designator L
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -l value - inductance value
            #  -m value - multiplier value, optional
            #  -temp value - device temperature, optional, optional
            #  -tc1 value - linear thermal coefficient, optional
            #  -tc2 value - quadratic thermal coefficient, optional
            # Simple inductor:
            # ```
            # LXXXXXXX n+ n- <value> <m=val> <temp=val> <tc1=val> <tc2=val>
            # ```
            # Example of class initialization:
            # ```
            # Inductor new 1 netp netm -l 1e3 -tc1 1 -temp {-eq temp_amb}
            # ```
            # Synopsis: name np nm -l value ?-m value? ?-temp value? ?-tc1 value? ?-tc2 value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Inductor` that describes inductor} {
                {-l= -required -help {Inductance value}}
                {-m= -help {Multiplier value}}
                {-temp= -help {Device temperature}}
                {-tc1= -help {Linear thermal coefficient}}
                {-tc2= -help {Quadratic thermal coefficient}}
                {name -help {Name of the device without first-letter designator L}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set lVal [dict get $arguments l]
            if {([llength $lVal]>1) && ([lindex $lVal 0] eq {-eq})} {
                lappend params [list -poseq l [lindex $lVal 1]]
            } else {
                lappend params [list -pos l $lVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {l name np nm}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next l[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for Inductor class
    oo::class create L {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Inductor
    }

    oo::class create SubcircuitInstance {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `SubcircuitInstance` that describes subcircuit instance.
            #  name - name of the device without first-letter designator X
            #  pins - list of pins `{{pinName nodeName} {pinName nodeName} ...}`
            #  subName - name of subcircuit definition
            #  params - list of parameters `{{?-eq? paramName paramValue} {?-eq? paramName paramValue}}`
            # ```
            # XYYYYYYY N1 <N2 N3 ...> SUBNAM
            # ```
            # Example of class initialization:
            # ```
            # SubcircuitInstance new 1 {{plus net1} {minus net2}} rcnet {{r 1} {-eq c cpar}}
            # ```
            ##nagelfar implicitvarcmd {argparse *Creates object of class 'SubcircuitInstance'*} name pins subName params
            argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -pfirst -help {Creates object of class 'SubcircuitInstance' that describes subcircuit instance} {
                {name -help {Name of the device without first-letter designator}}
                {pins -help {List of pins {{pinName nodeName} {pinName nodeName} ...}}}
                {subName -help {Name of subcircuit definition}}
                {params -help {List of parameters {{?-eq? paramName paramValue} {?-eq? paramName paramValue}}}}
            }
            set params [linsert $params 0 [list -posnocheck model $subName]]
            next x$name $pins $params
        }
    }

    # alias for SubcircuitInstance class
    oo::class create X {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass SubcircuitInstance
    }

    oo::class create VSwitch {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `VSwitch` that describes voltage controlled switch device.
            #  name - name of the device without first-letter designator S
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  ncp - name of node connected to positive controlling pin
            #  ncm - name of node connected to negative controlling pin
            #  -model value - model name
            #  -on/-off - initial state of switch
            # ```
            # SXXXXXXX N+ N- NC+ NC- MODEL <ON> <OFF>
            # ```
            # Example of class initialization:
            # ```
            # VSwitch new 1 net1 0 netc 0 -model sw1 -on
            # ```
            # Synopsis: name np nm ncp ncm -model value ?-on|-off?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `VSwitch` that describes voltage\
                                                                  controlled switch device} {
                {-model= -required -help {Model name}}
                {-on -forbid {off} -help {Initial on state of switch}}
                {-off -forbid {on} -help {Initial off state of switch}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
                {ncp -help {Name of node connected to positive controlling pin}}
                {ncm -help {Name of node connected to negative controlling pin}}
            }]
            lappend params [list -posnocheck model [dict get $arguments model]]
            if {[dict exists $arguments on]} {
                lappend params {-sw on}
            } elseif {[dict exists $arguments off]} {
                lappend params {-sw off}
            }

            next s[dict get $arguments name] [my FormPinNodeList $arguments {np nm ncp ncm}] $params
        }
    }

    # alias for VSwitch class
    oo::class create VSw {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass VSwitch
    }

    oo::class create CSwitch {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        # special positional parameter that is placed before model name
        constructor {args} {
            # Creates object of class `CSwitch` that describes current controlled switch device.
            #  name - name of the device without first-letter designator W
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -icntrl value - source of control current
            #  -model value - model name
            #  -on/-off - initial state of switch
            # ```
            # WYYYYYYY N+ N- VNAM MODEL <ON> <OFF>
            # ```
            # Example of class initialization:
            # ```
            # CSwitch new 1 net1 0 -icntrl v1 -model sw1 -on
            # ```
            # Synopsis: name np nm -icntrl value -model value ?-on|-off?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `CSwitch` that describes current\
                                                                  controlled switch device} {
                {-icntrl= -required -help {Source of control current}}
                {-model= -required -help {Model name}}
                {-on -forbid {off} -help {Initial on state of switch}}
                {-off -forbid {on} -help {Initial off state of switch}}
                {name -help {Name of the device without first-letter designator W}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            lappend params [list -posnocheck icntrl [dict get $arguments icntrl]]
            lappend params [list -posnocheck model [dict get $arguments model] -posnocheck]
            if {[dict exists $arguments on]} {
                lappend params {-sw on}
            } elseif {[dict exists $arguments off]} {
                lappend params {-sw off}
            }
            next w[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for CSwitch class
    oo::class create W {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass CSwitch
    }

    oo::class create SubcircuitInstanceAuto {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {subcktObj name nodes args} {
            # Creates object of class `SubcircuitInstanceAuto` that describes subcircuit instance with already created
            # subcircuit definition object.
            #  subcktObj - object of subcircuit that defines it's pins, subName and parameters
            #  nodes - list of nodes connected to pins in the same order as pins in subcircuit definition `{nodeName1
            #   nodeName2 ...}`
            #  args - parameters as argument in form : `-paramName {?-eq? paramValue} -paramName {?-eq? paramValue}`
            # ```
            # XYYYYYYY N1 <N2 N3 ...> SUBNAM
            # ```
            # Example of class initialization:
            # ```
            # SubcircuitInstanceAuto new $subcktObj 1 {net1 net2} -r 1 -c {-eq cpar}
            # ```
            # Synopsis: subcktObj name nodes ?-paramName {?-eq? paramValue} ...?

            # check that inputs object class is Subcircuit
            if {![info object class $subcktObj "::SpiceGenTcl::Subcircuit"]} {
                set objClass [info object class $subcktObj]
                error "Wrong object class '$objClass' is passed as subcktObj, should be '::SpiceGenTcl::Subcircuit'"
            }
            set subName [$subcktObj configure -name]
            set pinsNames [dict keys [$subcktObj actOnPin -get -all]]
            # check if number of pins in subcircuit definition matchs the number of supplied nodes
            if {[llength $pinsNames]!=[llength $nodes]} {
                return -code error "Wrong number of nodes '[llength $nodes]' in definition, should be\
                        '[llength $pinsNames]'"
            }
            set pinsList [lmap pinName $pinsNames node $nodes {join [list $pinName $node]}]
            if {[$subcktObj actOnParam -get -all] ne {}} {
                set paramDefList [lmap paramName [dict keys [$subcktObj actOnParam -get -all]] {subst -${paramName}=}]
            }
            if {[info exists paramDefList]} {
                # create definition for argparse module for passing parameters as optional arguments
                set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                        -inline -synopsis {subcktObj name nodes ?-parameter value ...?} -help {Subcircuit instance parameters} "
                    [join $paramDefList \n]
                "]
                # create list of parameters and values from which were supplied by args
                dict for {paramName value} $arguments {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            } else {
                if {"-help" in $args} {
                    argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                            -synopsis {subcktObj name nodes} -help {This subcircuit has no parameters} {}
                }
                set params {}
            }
            set params [linsert $params 0 [list -posnocheck model $subName]]
            next x$name $pinsList $params
        }
    }

    # alias for SubcircuitInstanceAuto class
    oo::class create XAuto {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass SubcircuitInstanceAuto
    }
}

namespace eval ::SpiceGenTcl::Common::Sources {

    oo::abstract create dc {
        superclass ::SpiceGenTcl::Device
        constructor {type args} {
            if {$type eq {v}} {
                set typeName voltage
            } else {
                set typeName current
            }
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help "Creates object of class '[string totitle ${type}dc]' that\
                    describes simple constant $typeName source" {
                {-dc= -required -help {DC value}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set dcVal [dict get $arguments dc]
            if {([llength $dcVal]>1) && ([lindex $dcVal 0] eq {-eq})} {
                lappend params [list -poseq dc [lindex $dcVal 1]]
            } else {
                lappend params [list -pos dc $dcVal]
            }
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    oo::abstract create ac {
        superclass ::SpiceGenTcl::Device
        constructor {type args} {
            if {$type eq {v}} {
                set typeName voltage
            } else {
                set typeName current
            }
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help "Creates object of class '[string totitle ${type}ac]' that\
                    describes ac $typeName source" {
                {-dc= -default 0 -help {DC voltage value}}
                {-ac= -required -help {AC voltage value}}
                {-acphase= -help {Phase of AC voltage}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set dcVal [dict get $arguments dc]
            if {([llength $dcVal]>1) && ([lindex $dcVal 0] eq {-eq})} {
                lappend params [list -poseq dc [lindex $dcVal 1]]
            } else {
                lappend params [list -pos dc $dcVal]
            }
            set acVal [dict get $arguments ac]
            lappend params {-posnocheck acsw ac}
            if {([llength $acVal]>1) && ([lindex $acVal 0] eq {-eq})} {
                lappend params [list -poseq ac [lindex $acVal 1]]
            } else {
                lappend params [list -pos ac $acVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {ac dc name np nm}} {
                    if {([llength $value]>1) && ([lindex $value 0] eq {-eq})} {
                        lappend params [list -poseq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list -pos $paramName $value]
                    }
                }
            }
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    oo::abstract create pulse {
        superclass ::SpiceGenTcl::Device
        mixin ::SpiceGenTcl::Utility
        constructor {type args} {
            if {$type eq {v}} {
                set typeName voltage
            } else {
                set typeName current
            }
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help "Creates object of class '[string totitle ${type}pulse]' that\
                    describes pulse $typeName source" {
                {-dc= -help {DC value}}
                {-ac= -help {AC value}}
                {-acphase= -require ac -help {AC phase}}
                {-voff|ioff|low= -required -help {Low value}}
                {-von|ion|high= -required -help {High value}}
                {-td= -required -help {Delay time}}
                {-tr= -required -help {Rise time}}
                {-tf= -required -help {Fall time}}
                {-pw|ton= -required -help {Width of pulse}}
                {-per|tper= -required -help {Period time}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            if {[dict exists $arguments dc]} {
                lappend params {-sw dc}
                set dcVal [dict get $arguments dc]
                if {([llength $dcVal]>1) && ([lindex $dcVal 0] eq {-eq})} {
                    lappend params [list -poseq dcval [lindex $dcVal 1]]
                } else {
                    lappend params [list -pos dcval $dcVal]
                }
            }
            if {[dict exists $arguments ac]} {
                lappend params {-posnocheck acsw ac}
                set acVal [dict get $arguments ac]
                if {([llength $acVal]>1) && ([lindex $acVal 0] eq {-eq})} {
                    lappend params [list -poseq ac [lindex $acVal 1]]
                } else {
                    lappend params [list -pos ac $acVal]
                }
                if {[dict exists $arguments acphase]} {
                    set acphaseVal [dict get $arguments acphase]
                    if {([llength $acphaseVal]>1) && ([lindex $acphaseVal 0] eq {-eq})} {
                        lappend params [list -poseq acphase [lindex $acphaseVal 1]]
                    } else {
                        lappend params [list -pos acphase $acphaseVal]
                    }
                }
            }
            set paramsOrder {low high td tr tf ton tper}
            lappend params {-posnocheck model pulse}
            my ParamsProcess $paramsOrder $arguments params
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    oo::abstract create sin {
        superclass ::SpiceGenTcl::Device
        mixin ::SpiceGenTcl::Utility
        constructor {type args} {
            if {$type eq {v}} {
                set typeName voltage
            } else {
                set typeName current
            }
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help "Creates object of class '[string totitle ${type}sin]' that\
                    describes sinusoidal $typeName source" {
                {-dc= -help {DC value}}
                {-ac= -help {AC value}}
                {-acphase= -require ac -help {phase of AC signal}}
                {-i0|voffset|ioffset|v0= -required -help {DC shift value}}
                {-ia|vamp|iamp|va= -required -help {Amplitude value}}
                {-freq= -required -help {Frequency of sinusoidal signal}}
                {-td= -help {Time delay}}
                {-theta= -require {td} -help {Damping factor}}
                {-phi|phase= -require {td theta} -help {Phase of signal}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            if {[dict exists $arguments dc]} {
                lappend params {-sw dc}
                set dcVal [dict get $arguments dc]
                if {([llength $dcVal]>1) && ([lindex $dcVal 0] eq {-eq})} {
                    lappend params [list -poseq dcval [lindex $dcVal 1]]
                } else {
                    lappend params [list -pos dcval $dcVal]
                }
            }
            if {[dict exists $arguments ac]} {
                lappend params {-posnocheck acsw ac}
                set acVal [dict get $arguments ac]
                if {([llength $acVal]>1) && ([lindex $acVal 0] eq {-eq})} {
                    lappend params [list -poseq ac [lindex $acVal 1]]
                } else {
                    lappend params [list -pos ac $acVal]
                }
                if {[dict exists $arguments acphase]} {
                    set acphaseVal [dict get $arguments acphase]
                    if {([llength $acphaseVal]>1) && ([lindex $acphaseVal 0] eq {-eq})} {
                        lappend params [list -poseq acphase [lindex $acphaseVal 1]]
                    } else {
                        lappend params [list -pos acphase $acphaseVal]
                    }
                }
            }
            set paramsOrder {v0 va freq td theta phase}
            lappend params {-posnocheck model sin}
            my ParamsProcess $paramsOrder $arguments params
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    oo::abstract create exp {
        superclass ::SpiceGenTcl::Device
        mixin ::SpiceGenTcl::Utility
        constructor {type args} {
            if {$type eq {v}} {
                set typeName voltage
            } else {
                set typeName current
            }
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help "Creates object of class '[string totitle ${type}exp]' that\
                    describes exponential $typeName source" {
                {-dc= -help {DC value}}
                {-ac= -help {AC value}}
                {-acphase= -require ac -help {}}
                {-i1|v1= -required -help {Initial value}}
                {-i2|v2= -required -help {Pulsed value}}
                {-td1= -required -help {Rise delay time}}
                {-tau1= -required -help {Rise time constant}}
                {-td2= -required -help {Fall delay time}}
                {-tau2= -required -help {Fall time constant}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            if {[dict exists $arguments dc]} {
                lappend params {-sw dc}
                set dcVal [dict get $arguments dc]
                if {([llength $dcVal]>1) && ([lindex $dcVal 0] eq {-eq})} {
                    lappend params [list -poseq dcval [lindex $dcVal 1]]
                } else {
                    lappend params [list -pos dcval $dcVal]
                }
            }
            if {[dict exists $arguments ac]} {
                lappend params {-posnocheck acsw ac}
                set acVal [dict get $arguments ac]
                if {([llength $acVal]>1) && ([lindex $acVal 0] eq {-eq})} {
                    lappend params [list -poseq ac [lindex $acVal 1]]
                } else {
                    lappend params [list -pos ac $acVal]
                }
                if {[dict exists $arguments acphase]} {
                    set acphaseVal [dict get $arguments acphase]
                    if {([llength $acphaseVal]>1) && ([lindex $acphaseVal 0] eq {-eq})} {
                        lappend params [list -poseq acphase [lindex $acphaseVal 1]]
                    } else {
                        lappend params [list -pos acphase $acphaseVal]
                    }
                }
            }
            set paramsOrder {v1 v2 td1 tau1 td2 tau2}
            lappend params {-posnocheck model exp}
            my ParamsProcess $paramsOrder $arguments params
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    oo::abstract create pwl {
        superclass ::SpiceGenTcl::Device
        constructor {type args} {
            if {$type eq {v}} {
                set typeName voltage
            } else {
                set typeName current
            }
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help "Creates object of class '[string totitle ${type}pwl]' that\
                    describes piece-wise $typeName source" {
                {-dc= -help {DC value}}
                {-ac= -help {AC value}}
                {-acphase= -require ac -help {Phase of AC signal}}
                {-seq= -required -help {Sequence of pwl points in form {t0 i0 t1 i1 t2 i2 t3 i3 ...}}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set start 0
            if {[dict exists $arguments dc]} {
                lappend paramList {-sw dc}
                set dcVal [dict get $arguments dc]
                if {([llength $dcVal]>1) && ([lindex $dcVal 0] eq {-eq})} {
                    lappend paramList [list -poseq dcval [lindex $dcVal 1]]
                } else {
                    lappend paramList [list -pos dcval $dcVal]
                }
                incr start 2
            }
            if {[dict exists $arguments ac]} {
                lappend paramList {-posnocheck acsw ac}
                set acVal [dict get $arguments ac]
                if {([llength $acVal]>1) && ([lindex $acVal 0] eq {-eq})} {
                    lappend paramList [list -poseq ac [lindex $acVal 1]]
                } else {
                    lappend paramList [list -pos ac $acVal]
                }
                if {[dict exists $arguments acphase]} {
                    set acphaseVal [dict get $arguments acphase]
                    if {([llength $acphaseVal]>1) && ([lindex $acphaseVal 0] eq {-eq})} {
                        lappend paramList [list -poseq acphase [lindex $acphaseVal 1]]
                    } else {
                        lappend paramList [list -pos acphase $acphaseVal]
                    }
                    incr start 1
                }
                incr start 2
            }
            set pwlSeqVal [dict get $arguments seq]
            set pwlSeqLen [llength $pwlSeqVal]
            if {$pwlSeqLen%2} {
                return -code error "Number of elements '$pwlSeqLen' in pwl sequence is odd in element\
                        '$type[dict get $arguments name]', must be even"
            } elseif {$pwlSeqLen<4} {
                return -code error "Number of elements '$pwlSeqLen' in pwl sequence in element\
                        '$type[dict get $arguments name]' must be >=4"
            }
            # parse pwlSeq argument
            for {set i 0} {$i<[llength $pwlSeqVal]/2} {incr i} {
                set 2i [* 2 $i]
                set 2ip1 [+ $2i 1]
                lappend params [list t$i [lindex $pwlSeqVal $2i]] [list $type$i [lindex $pwlSeqVal $2ip1]]
            }
            foreach param $params {
                if {([llength [lindex $param 1]]>1) && ([lindex [lindex $param 1] 0] eq {-eq})} {
                    lappend paramList [list -poseq [lindex $param 0] [lindex [lindex $param 1] 1]]
                } else {
                    lappend paramList [list -pos [lindex $param 0] [lindex $param 1]]
                }
            }
            set paramList [linsert $paramList $start {-posnocheck model pwl}]
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $paramList
        }
    }

    oo::abstract create sffm {
        superclass ::SpiceGenTcl::Device
        mixin ::SpiceGenTcl::Utility
        constructor {type args} {
            if {$type eq {v}} {
                set typeName voltage
            } else {
                set typeName current
            }
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help "Creates object of class '[string totitle ${type}sffm]' that\
                    describes single-frequency FM $typeName source" {
                {-dc= -help {DC value}}
                {-ac= -help {AC value}}
                {-acphase= -require ac -help {Phase of AC signal}}
                {-i0|voff|ioff|v0= -required -help {Initial value}}
                {-ia|vamp|iamp|va= -required -help {Pulsed value}}
                {-fcar|fc= -required -help {Carrier frequency}}
                {-mdi= -required -help {Modulation index}}
                {-fsig|fs= -required -help {Signal frequency}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            if {[dict exists $arguments dc]} {
                lappend params {-sw dc}
                set dcVal [dict get $arguments dc]
                if {([llength $dcVal]>1) && ([lindex $dcVal 0] eq {-eq})} {
                    lappend params [list -poseq dcval [lindex $dcVal 1]]
                } else {
                    lappend params [list -pos dcval $dcVal]
                }
            }
            if {[dict exists $arguments ac]} {
                lappend params {-posnocheck acsw ac}
                set acVal [dict get $arguments ac]
                if {([llength $acVal]>1) && ([lindex $acVal 0] eq {-eq})} {
                    lappend params [list -poseq ac [lindex $acVal 1]]
                } else {
                    lappend params [list -pos ac $acVal]
                }
                if {[dict exists $arguments acphase]} {
                    set acphaseVal [dict get $arguments acphase]
                    if {([llength $acphaseVal]>1) && ([lindex $acphaseVal 0] eq {-eq})} {
                        lappend params [list -poseq acphase [lindex $acphaseVal 1]]
                    } else {
                        lappend params [list -pos acphase $acphaseVal]
                    }
                }
            }
            set paramsOrder {v0 va fc mdi fs}
            lappend params {-posnocheck model sffm}
            my ParamsProcess $paramsOrder $arguments params
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    oo::class create Vdc {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::dc
        constructor {args} {
            # Creates object of class `Vdc` that describes simple constant voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -dc value - DC voltage value
            # ```
            # VYYYYYYY n+ n- <<DC> DC/TRAN VALUE>>
            # ```
            # Example of class initialization:
            # ```
            # Vdc new 1 netp netm -dc 10
            # ```
            # Synopsis: name np nm -dc value
            next v {*}$args
        }
    }

    oo::class create Vac {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::ac
        constructor {args} {
            # Creates object of class `Vac` that describes ac voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -ac value - AC voltage value
            #  -acphase value - phase of AC voltage
            # ```
            # VYYYYYYY n+ n- <AC<ACMAG<ACPHASE>>>
            # ```
            # Example of class initialization:
            # ```
            # Vac new 1 netp netm -ac 10 -acphase 45
            # ```
            # Synopsis: name np nm -ac value ?-acphase value?
            next v {*}$args

        }
    }

    oo::class create Vpulse {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::pulse
        constructor {args} {
            # Creates object of class `Vpulse` that describes pulse voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -low value - low value, aliases: `-voff`, `-ioff`
            #  -high value - high value, aliases: `-von`, `-ion`
            #  -td value - time delay
            #  -tr value - rise time
            #  -tf value - fall time
            #  -ton value - width of pulse, alias `-pw`
            #  -tper value - period time, alias `-per`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # VYYYYYYY n+ n- PULSE(V1 V2 TD TR TF PW PER)
            # ```
            # Example of class initialization:
            # ```
            # Vpulse new 1 net1 net2 -low 0 -high 1 -td {td -eq} -tr 1e-9 -tf 1e-9 -pw 10e-6 -per 20e-6
            # ```
            # Synopsis: name np nm -voff|ioff|low value -von|ion|high value -td value -tr value -tf value
            #   -pw|ton value ?-dc value? ?-ac value ?-acphase value??
            next v {*}$args
        }
    }

    oo::class create Vsin {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::sin
        constructor {args} {
            # Creates object of class `Vsin` that describes sinusoidal voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -v0 value - DC shift value, aliases: `-voffset`, `-i0`, `-ioffset`
            #  -va value - amplitude value, aliases: `-vamp`, `-ia`, `-iamp`
            #  -freq value - frequency of sinusoidal signal
            #  -td value - time delay, optional
            #  -theta value - damping factor, optional, requires `-td`
            #  -phase value - phase of signal, optional, requires `-td` and `-phase`, alias `-phi`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requiress `-ac`
            # ```
            # VYYYYYYY n+ n- SIN(VO VA FREQ TD THETA PHASE)
            # ```
            # Example of class initialization:
            # ```
            # Vsin new 1 net1 net2 -v0 0 -va 2 -freq {-eq freq} -td 1e-6 -theta {-eq theta}
            # ```
            # Synopsis: name np nm -i0|voffset|ioffset|v0 value -ia|vamp|iamp|va value -freq value
            #   ?-td value ?-theta value ?-phi|phase value???
            next v {*}$args
        }
    }

    oo::class create Vexp {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::exp
        constructor {args} {
            # Creates object of class `Vexp` that describes exponential voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -v1 value - initial value
            #  -v2 value - pulsed value
            #  -td1 value - rise delay time
            #  -tau1 value - rise time constant
            #  -td2 value - fall delay time
            #  -tau2 value - fall time constant
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # VYYYYYYY n+ n- EXP(V1 V2 TD1 TAU1 TD2 TAU2)
            # ```
            # Example of class initialization:
            # ```
            # Vexp new 1 net1 net2 -v1 0 -v2 1 -td1 1e-9 -tau1 1e-9 -td2 {-eq td2} -tau2 10e-6
            # ```
            # Synopsis: name np nm -i1|v1 value -i2|v2 value -td1 value -tau1 value -td2 value -tau2 value
            #   ?-phi|phase value???
            next v {*}$args
        }
    }

    oo::class create Vpwl {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::pwl
        constructor {args} {
            # Creates object of class `Vpwl` that describes piece-wise voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -seq list - sequence of pwl points in form `{t0 v0 t1 v1 t2 v2 t3 v3 ...}`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # VYYYYYYY n+ n- PWL (T1 V1 <T2 V2 T3 V3 T4 V4 ...>)
            # ```
            # Example of class initialization:
            # ```
            # Vpwl new 1 np nm -seq {0 0 {-eq t1} 1 2 2 3 3 4 4}
            # ```
            # Synopsis: name np nm -seq list ?-phase|phi value???
            next v {*}$args
        }
    }

    oo::class create Vsffm {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::sffm
        constructor {args} {
            # Creates object of class `Vsffm` that describes single-frequency FM voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -v0 value - initial value, aliases: `-voff`, `-i0`, `-ioff`
            #  -va value - pulsed value, aliases: `-vamp`, `-ia`, -iamp`
            #  -fc value - carrier frequency, alias `-fcar`
            #  -mdi value - modulation index
            #  -fs value - signal frequency, alias `-fsig`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # VYYYYYYY n+ n- SFFM(VO VA FC MDI FS)
            # ```
            # Example of class initialization:
            # ```
            # Vsin new 1 net1 net2 -v0 0 -va 1 -fc {-eq freq} -mdi 0 -fs 1e3
            # ```
            # Synopsis: name np nm -i0|voff|ioff|v0 value -ia|vamp|iamp|va value -fc|fcar value -mdi value
            #   -fs|fsig ?-phi|phase value???
            next v {*}$args
        }
    }

    oo::class create Idc {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::dc
        constructor {args} {
            # Creates object of class `Idc` that describes simple constant current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -dc value - DC voltage value
            # ```
            # IYYYYYYY n+ n- <<DC> DC/TRAN VALUE>>
            # ```
            # Example of class initialization:
            # ```
            # Idc new 1 netp netm -dc 10
            # ```
            # Synopsis: name np nm -dc value
            next i {*}$args
        }
    }

    oo::class create Iac {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::ac
        constructor {args} {
            # Creates object of class `Iac` that describes ac current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -dc value - AC current value
            #  -acphase value - phase of AC current
            # ```
            # IYYYYYYY n+ n- <AC<ACMAG<ACPHASE>>>
            # ```
            # Example of class initialization:
            # ```
            # Iac new 1 netp netm -ac 10 -acphase 45
            # ```
            # Synopsis: name np nm -ac value ?-acphase value?
            next i {*}$args
        }
    }

    oo::class create Ipulse {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::pulse
        constructor {args} {
            # Creates object of class `Ipulse` that describes pulse current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -low value - low value, aliases: `-voff`, `-ioff`
            #  -high value - high value, aliases: `-von`, `-ion`
            #  -td value - time delay
            #  -tr value - rise time
            #  -tf value - fall time
            #  -pw value - width of pulse, alias `-ton`
            #  -per value - period time, alias `-tper`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # IYYYYYYY n+ n- PULSE(V1 V2 TD TR TF PW PER)
            # ```
            # Example of class initialization:
            # ```
            # Ipulse new 1 net1 net2 -low 0 -high 1 -td {-eq td} -tr 1e-9 -tf 1e-9 -pw 10e-6 -per 20e-6
            # ```
            # Synopsis: name np nm -voff|ioff|low value -von|ion|high value -td value -tr value -tf value
            #   -pw|ton value ?-phase|phi value???
            next i {*}$args
        }
    }

    oo::class create Isin {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::sin
        constructor {args} {
            # Creates object of class `Isin` that describes sinusoidal current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -i0 value - DC shift value, aliases: `-voffset`, `-v0`, `-ioffset`
            #  -ia value - amplitude value, aliases: `-vamp`, `-va`, `-iamp`
            #  -freq value - frequency of sinusoidal signal
            #  -td value - time delay, optional
            #  -theta value - damping factor, optional, requires `-td`
            #  -phase value - phase of signal, optional, requires `-td` and `-phase`, alias `-phi`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # IYYYYYYY n+ n- SIN(VO VA FREQ TD THETA PHASE)
            # ```
            # Example of class initialization:
            # ```
            # Isin new 1 net1 net2 -i0 0 -ia 2 -freq {-eq freq} -td 1e-6 -theta {-eq theta}
            # ```
            # Synopsis: name np nm -i0|ioffset value -ia|iamp value -freq value ?-td value ?-theta value
            #   ?-phase|phi value???
            next i {*}$args
        }
    }

    oo::class create Iexp {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::exp
        constructor {args} {
            # Creates object of class `Iexp` that describes exponential current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -i1 value - initial value
            #  -i2 value - pulsed value
            #  -td1 value - rise delay time
            #  -tau1 value - rise time constant
            #  -td2 value - fall delay time
            #  -tau2 value - fall time constant
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # IYYYYYYY n+ n- EXP(V1 V2 TD1 TAU1 TD2 TAU2)
            # ```
            # Example of class initialization:
            # ```
            # Iexp new 1 net1 net2 -i1 0 -i2 1 -td1 1e-9 -tau1 1e-9 -td2 {-eq td2} -tau2 10e-6
            # ```
            # Synopsis: name np nm -i1 value -i2 value -td1 value -tau1 value -td2 value -tau2 value
            #   ?-phase|phi value???
            next i {*}$args
        }
    }

    oo::class create Ipwl {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::pwl
        constructor {args} {
            # Creates object of class `Ipwl` that describes piece-wise current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -seq list - sequence of pwl points in form `{t0 i0 t1 i1 t2 i2 t3 i3 ...}`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # IYYYYYYY n+ n- PWL (T1 I1 <T2 I2 T3 I3 T4 I4 ...>)
            # ```
            # Example of class initialization:
            # ```
            # Ipwl new 1 np nm -seq {0 0 {-eq t1} 1 2 2 3 3 4 4}
            # ```
            # Synopsis: name np nm -seq list ?-phase|phi value???
            next i {*}$args
        }
    }

    oo::class create Isffm {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::sffm
        constructor {args} {
            # Creates object of class `Isffm` that describes single-frequency FM current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -i0 value - initial value, aliases: `-voff`, `-v0`, `-ioff`
            #  -ia value - pulsed value, aliases: `-vamp`, `-va`, `-iamp`
            #  -fc value - carrier frequency, alias `-fcar`
            #  -mdi value - modulation index
            #  -fs value - signal frequency, alias `-fsig`
            #  -dc value - DC value, optional
            #  -ac value - AC value, optional
            #  -acphase value - phase of AC signal, optional, requires `-ac`
            # ```
            # IYYYYYYY n+ n- SFFM(VO VA FC MDI FS)
            # ```
            # Example of class initialization:
            # ```
            # Isin new 1 net1 net2 -i0 0 -ia 1 -fc {-eq freq} -mdi 0 -fs 1e3
            # ```
            # Synopsis: name np nm -i0|voff|ioff|v0 value -ia|vamp|iamp|va value -fc|fcar value -mdi value
            #   -fs|fsig value ?-phi|phase value???
            next i {*}$args
        }
    }

    oo::class create Vccs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Vccs` that describes linear voltage-controlled current source.
            #  name - name of the device without first-letter designator G
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  ncp - name of node connected to positive controlling pin
            #  ncm - name of node connected to negative controlling pin
            #  -trcond value - transconductance
            #  -m value - multiplier factor, optional
            # ```
            # GXXXXXXX N+ N- NC+ NC- VALUE <m=val>
            # ```
            # Example of class initialization:
            # ```
            # Vccs new 1 net1 0 netc 0 -trcond 10 -m 1
            # ```
            # Synopsis: name np nm ncp ncm -trcond value ?-m value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Vccs` that describes linear\
                                                                  voltage-controlled current source} {
                {-trcond -required -help Transconductance}
                {-m= -help {Multiplier factor}}
                {name -help {Name of the device without first-letter designator G}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
                {ncp -help {Name of node connected to positive controlling pin}}
                {ncm -help {Name of node connected to negative controlling pin}}
            }]
            set trcondVal [dict get $arguments trcond]
            if {([llength $trcondVal]>1) && ([lindex $trcondVal 0] eq {-eq})} {
                lappend params [list -poseq trcond [lindex $trcondVal 1]]
            } else {
                lappend params [list -pos trcond $trcondVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {trcond name np nm ncp ncm}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next g[dict get $arguments name] [my FormPinNodeList $arguments {np nm ncp ncm}] $params
        }
    }

    # alias for Vccs class
    oo::class create G {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Vccs
    }

    oo::class create Vcvs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Vcvs` that describes linear voltage-controlled current source.
            #  name - name of the device without first-letter designator E
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  ncp - name of node connected to positive controlling pin
            #  ncm - name of node connected to negative controlling pin
            #  -gain value - voltage gain
            # ```
            # EXXXXXXX N+ N- NC+ NC- VALUE
            # ```
            # Example of class initialization:
            # ```
            # Vcvs new 1 net1 0 netc 0 -gain 10
            # ```
            # Synopsis: name np nm ncp ncm -gain value
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Vcvs` that describes linear\
                                                                  voltage-controlled current source} {
                {-gain -required -help {Voltage gain}}
                {name -help {Name of the device without first-letter designator E}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
                {ncp -help {Name of node connected to positive controlling pin}}
                {ncm -help {Name of node connected to negative controlling pin}}
            }]
            set gainVal [dict get $arguments gain]
            if {([llength $gainVal]>1) && ([lindex $gainVal 0] eq {-eq})} {
                lappend params [list -poseq vgain [lindex $gainVal 1]]
            } else {
                lappend params [list -pos vgain $gainVal]
            }
            next e[dict get $arguments name] [my FormPinNodeList $arguments {np nm ncp ncm}] $params
        }
    }

    # alias for Vcvs class
    oo::class create E {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Vcvs
    }

    oo::class create Cccs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Cccs` that describes linear current-controlled current source.
            #  name - name of the device without first-letter designator F
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -consrc value - name of controlling source
            #  -gain value - current gain
            #  -m value - parallel source multiplicator
            # ```
            # FXXXXXXX N+ N- VNAM VALUE <m=val>
            # ```
            # Example of class initialization:
            # ```
            # Cccs new 1 net1 0 netc 0 -consrc vc -gain 10 -m 1
            # ```
            # Synopsis: name np nm -consrc value -gain value ?-m value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Cccs` that describes linear\
                                                                  current-controlled current source} {
                {-consrc -required -help {Name of controlling source}}
                {-gain -required -help {Current gain}}
                {-m= -help {Parallel source multiplicator}}
                {name -help {Name of the device without first-letter designator F}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set consrcVal [dict get $arguments consrc]
            lappend params [list -posnocheck consrc $consrcVal]
            set gainVal [dict get $arguments gain]
            if {([llength $gainVal]>1) && ([lindex $gainVal 0] eq {-eq})} {
                lappend params [list -poseq igain [lindex $gainVal 1]]
            } else {
                lappend params [list -pos igain $gainVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {consrc gain name np nm}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next f[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for Cccs class
    oo::class create F {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Cccs
    }

    oo::class create Ccvs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Ccvs` that describes linear current-controlled current source.
            #  name - name of the device without first-letter designator H
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -consrc value - name of controlling source
            #  -transr value - transresistance
            # ```
            # HXXXXXXX N+ N- VNAM VALUE
            # ```
            # Example of class initialization:
            # ```
            # Ccvs new 1 net1 0 -consrc vc -transr {-eq tres}
            # ```
            # Synopsis: name np nm -consrc value -transr value
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Ccvs` that describes linear\
                                                                  current-controlled current source} {
                {-consrc -required -help {Name of controlling source}}
                {-transr -required -help Transresistance}
                {name -help {Name of the device without first-letter designator H}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set consrcVal [dict get $arguments consrc]
            lappend params [list -posnocheck consrc $consrcVal]
            set transrVal [dict get $arguments transr]
            if {([llength $transrVal]>1) && ([lindex $transrVal 0] eq {-eq})} {
                lappend params [list -poseq transr [lindex $transrVal 1]]
            } else {
                lappend params [list -pos transr $transrVal]
            }
            next h[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for Ccvs class
    oo::class create H {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Ccvs
    }

}
