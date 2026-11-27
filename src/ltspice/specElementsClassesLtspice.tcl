#  .|'''.|            ||                   ..|'''.|                   |''||''|         '||'
#  ||..  '  ... ...  ...    ....    ....  .|'     '    ....  .. ...      ||      ....   ||
#   ''|||.   ||'  ||  ||  .|   '' .|...|| ||    .... .|...||  ||  ||     ||    .|   ''  ||
# .     '||  ||    |  ||  ||      ||      '|.    ||  ||       ||  ||     ||    ||       ||
# |'....|'   ||...'  .||.  '|...'  '|...'  ''|...'|   '|...' .||. ||.   .||.    '|...' .||.
#            ||
#           ''''
# specElementsClassesLtspice.tcl
# Describes LTspice elements classes
#
# Copyright (c) 2024 George Yashin, georgtree@gmail.com
#
# MIT License
# See the file "LICENSE.txt" for information on usage and redistribution
# of this file, and for a DISCLAIMER OF ALL WARRANTIES.

namespace eval ::SpiceGenTcl {
    namespace eval Ltspice::BasicDevices {
        namespace export Resistor R  Capacitor C Inductor L SubcircuitInstance X SubcircuitInstanceAuto XAuto VSwitch\
                VSw CSwitch W
    }
    namespace eval Ltspice::Sources {
        namespace export Vdc Idc Vac Iac Vpulse Ipulse Vsin Isin Vexp Iexp Vpwl Ipwl Vsffm Isffm Vam Iam Vccs G Vcvs E\
                Cccs F Ccvs H BehaviouralSource B Vport
    }
    namespace eval Ltspice::SemiconductorDevices {
        namespace export Diode D Bjt Q Jfet J Mesfet Z Mosfet M
    }
}

namespace eval ::SpiceGenTcl::Ltspice::BasicDevices {

    oo::class create Resistor {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::BasicDevices::Resistor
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
            #  -c value - capacitance value or equation
            #  -q value - charge equation
            #  -m value - multiplier value, optional
            #  -temp value - device temperature, optional
            #  -ic value - initial voltage on capacitor, optional
            #  -rser value - series resistance, optional
            #  -lser value - series inductance, optional
            #  -rpar value - parallel resistance, optional
            #  -cpar value - parallel capacitor, optional
            #  -rlshunt value - shunt resistance across series inductance, optional
            # Capacitor type could be specified with additional switch `-q` if we want to model circuit's variable
            # dependent capacitor.
            # Simple capacitor:
            # ```
            # Cnnn n1 n2 <capacitance> [ic=<value>]
            # + [Rser=<value>] [Lser=<value>] [Rpar=<value>]
            # + [Cpar=<value>] [m=<value>]
            # + [RLshunt=<value>] [temp=<value>]
            # ```
            # Example of class initialization as a simple capacitor:
            # ```
            # Capacitor new 1 netp netm -r 1e-6 -temp {-eq temp}
            # ```
            # Behavioral capacitor with Q expression:
            # ```
            # Cnnn n1 n2 Q=<expression> [ic=<value>] [m=<value>]
            # ```
            # Example of class initialization:
            # ```
            # Capacitor new 1 netp netm -q "V(a)+V(b)+pow(V(c),2)"
            # ```
            # Synopsis: name np nm -c value ?-m value? ?-temp value? ?-ic value? ?-rser value? ?-lser value?
            #   ?-rpar value? ?-cpar value? ?-rlshunt value?
            # Synopsis: name np nm -q value ?-m value? ?-ic value? ?-rser value? ?-lser value? ?-rpar value?
            #   ?-cpar value? ?-rlshunt value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class 'Capacitor' that describes\
                                                                   capacitor} {
                {-c= -forbid q -help {Capacitance value or equation}}
                {-q= -forbid c -help {Charge equation}}
                {-m= -help {Multiplier value}}
                {-temp= -forbid q -help {Device temperature}}
                {-ic= -help {Initial voltage on capacitor}}
                {-rser= -help {Series resistance}}
                {-lser= -help {Series inductance}}
                {-rpar= -help {Parallel resistance}}
                {-cpar= -help {Parallel capacitor}}
                {-rlshunt= -help {Shunt resistance across series inductance}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set params {}
            if {[dict exists $arguments c]} {
                set cVal [dict get $arguments c]
                if {([llength $cVal]>1) && ([lindex $cVal 0] eq {-eq})} {
                    lappend params [list -poseq c [lindex $cVal 1]]
                } else {
                    lappend params [list -pos c $cVal]
                }
            } elseif {![dict exists $arguments q]} {
                return -code error {Capacitor value must be specified with '-c value'}
            }
            if {[dict exists $arguments q]} {
                set qVal [dict get $arguments q]
                lappend params [list -eq q $qVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {c q name np nm}} {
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
            #  -flux value - equation for the flux
            #  -hyst - nonlinear inductor model switch
            #  -m value- number of parallel units
            #  -ic value - initial current
            #  -temp value - device temperature
            #  -tc1 value - linear inductance temperature coefficient
            #  -tc2 value - quadratic inductance temperature coefficient
            #  -rser value - series resistance
            #  -rpar value - parallel resistance
            #  -cpar value - parallel capacitor
            #  -hc value - coercive force
            #  -br value - remnant flux density
            #  -bs value - saturation flux density
            #  -lm value - magnetic Length (excl. gap)
            #  -lg value - length of gap
            #  -a value - cross sectional area
            #  -n value - number of turns
            # Inductor type could be specified with additional switches: `-beh` if we want to model circuit's variable
            # dependent inductor, or `-model modelName` if we want to simulate inductor with model card.
            # Simple inductor:
            # ```
            # LYYYYYYY n+ n- <value> <m=val>
            # + <scale=val> <temp=val> <dtemp=val> <tc1=val>
            # + <tc2=val> <ic=init_condition>
            # ```
            # Example of class initialization as a simple inductor:
            # ```
            # Inductor new 1 netp netm -l 1e-6 -tc1 1 -temp {-eq temp}
            # ```
            # Behavioral inductor:
            # ```
            # LYYYYYYY n+ n- L={expression} <tc1=val> <tc2=val>
            # ```
            # Example of class initialization:
            # ```
            # Inductor new 1 netp netm -l "V(a)+V(b)+pow(V(c),2)" -beh -tc1 1
            # ```
            # Inductor with model card:
            # ```
            # LYYYYYYY n+ n- <value> <mname> <nt=val> <m=val>
            # + <scale=val> <temp=val> <dtemp=val> <tc1=val>
            # + <tc2=val> <ic=init_condition>
            # ```
            # Example of class initialization:
            # ```
            # Inductor new 1 netp netm -l 1e-6 -model indm
            # ```
            # Synopsis: name np nm -l value ?-tc1 value? ?-tc2 value? ?-m value? ?-temp value|-dtemp value?
            #   ?-scale value? ?-ic value?
            # Synopsis: name np nm -beh -l value ?-tc1 value? ?-tc2 value?
            # Synopsis: name np nm -model value ?-l value? ?-temp value|-dtemp value? ?-m value? ?scale value?
            #   ?-ic value? ?-nt value? ?-tc1 value? ?-tc2 value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class 'Inductor' that describes inductor} {
                {-l= -forbid {flux hyst} -help {Inductance value}}
                {-flux= -forbid {l hyst} -help {Equation for the flux}}
                {-hyst -forbid {l flux} -reciprocal -require {hc br bs lm lg a n} -help {Nonlinear inductor model\
                                                                                                 switch}}
                {-m= -help {Number of parallel units}}
                {-ic= -help {Initial current}}
                {-temp= -help {Device temperature}}
                {-tc1= -help {Linear inductance temperature coefficient}}
                {-tc2= -help {Quadratic inductance temperature coefficient}}
                {-rser= -help {Series resistance}}
                {-rpar= -help {Parallel resistance}}
                {-cpar= -help {Parallel capacitor}}
                {-hc= -help {Coercive force}}
                {-br= -help {Remnant flux density}}
                {-bs= -help {Saturation flux density}}
                {-lm= -help {Magnetic Length (excl. gap)}}
                {-lg= -help {Length of gap}}
                {-a= -help {Cross sectional area}}
                {-n= -help {Number of turns}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set params {}
            if {[dict exists $arguments l]} {
                set lVal [dict get $arguments l]
                if {([llength $lVal]>1) && ([lindex $lVal 0] eq {-eq})} {
                    lappend params [list -poseq l [lindex $lVal 1]]
                } else {
                    lappend params [list -pos l $lVal]
                }
            } elseif {![dict exists $arguments flux] && ![dict exists $arguments hyst]} {
                return -code error {Inductor value must be specified with '-l value'}
            }
            if {[dict exists $arguments flux]} {
                set fluxVal [dict get $arguments flux]
                lappend params [list -eq flux [dict get $arguments flux]]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {l flux hyst name np nm}} {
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

    oo::class create VSwitch {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::BasicDevices::VSwitch
    }

    # alias for VSwitch class
    oo::class create VSw {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass VSwitch
    }

    oo::class create CSwitch {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::BasicDevices::CSwitch
    }

    # alias for CSwitch class
    oo::class create W {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass CSwitch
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
            # Xxxx n1 n2 n3... <subckt name> [<parameter>=<expression>]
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
            # Xxxx n1 n2 n3... <subckt name> [<parameter>=<expression>]
            # ```
            # Example of class initialization:
            # ```
            # SubcircuitInstanceAuto new $subcktObj 1 {net1 net2} -r 1 -c {-eq cpar}
            # ```
            # Synopsis: subcktObj name nodes ?-paramName {?-eq? paramValue} ...?

            # check that inputs object class is Subcircuit
            if {![info object class $subcktObj "::SpiceGenTcl::Subcircuit"]} {
                set objClass [info object class $subcktObj]
                return -code error "Wrong object class '$objClass' is passed as subcktObj, should be\
                        '::SpiceGenTcl::Subcircuit'"
            }
            # get name of subcircuit
            set subName [$subcktObj configure -name]
            # get pins names of subcircuit
            set pinsNames [dict keys [$subcktObj actOnPin -get -all]]
            # check if number of pins in subcircuit definition matchs the number of supplied nodes
            if {[llength $pinsNames]!=[llength $nodes]} {
                return -code error "Wrong number of nodes '[llength $nodes]' in definition, should be\
                        '[llength $pinsNames]'"
            }
            # create list of pins and connected nodes
            foreach pinName $pinsNames node $nodes {
                lappend pinsList [list $pinName $node]
            }
            # get parameters names of subcircuit
            if {[$subcktObj actOnParam -get -all] ne {}} {
                set paramsNames [dict keys [$subcktObj actOnParam -get -all]]
                foreach paramName $paramsNames {
                    lappend paramDefList -${paramName}=
                }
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

namespace eval ::SpiceGenTcl::Ltspice::Sources {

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
                {-dc= -required -help {DC voltage value}}
                {-rser= -help {Series resistor value}}
                {-cpar= -help {Parallel capacitor value}}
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
            dict for {paramName value} $arguments {
                if {$paramName ni {dc name np nm}} {
                    if {([llength $value]>1) && ([lindex $value 1] eq {-eq})} {
                        lappend params [list $paramName [lindex $value 0] -eq]
                    } else {
                        lappend params [list $paramName {*}$value]
                    }
                }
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
                {-rser= -help {Series resistor value}}
                {-cpar= -help {Parallel capacitor value}}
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
            if {([llength $acVal]>1) && ([lindex $acVal 0] eq {-eq})} {
                lappend params [list -eq ac [lindex $acVal 1]]
            } else {
                lappend params [list ac $acVal]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {dc ac name np nm}} {
                    if {([llength $value]>1) && ([lindex $value 1] eq {-eq})} {
                        lappend params [list $paramName [lindex $value 0] -eq]
                    } else {
                        lappend params [list $paramName {*}$value]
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
                {-voff|ioff|low= -required -help {Low value}}
                {-von|ion|high= -required -help {High value}}
                {-td= -required -help {Delay time}}
                {-tr= -required -help {Rise time}}
                {-tf= -required -help {Fall time}}
                {-pw|ton= -required -help {Width of pulse}}
                {-per|tper= -required -help {Period time}}
                {-ncycles|npulses= -help {Number of pulses}}
                {-rser= -help {Series resistor value}}
                {-cpar= -help {Parallel capacitor value}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set paramsOrder {low high td tr tf ton tper npulses}
            lappend params {-posnocheck model pulse}
            my ParamsProcess $paramsOrder $arguments params
            dict for {paramName value} $arguments {
                if {($paramName ni $paramsOrder) && ($paramName ni {name np nm})} {
                    if {([llength $value]>1) && ([lindex $value 0] eq {-eq})} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName {*}$value]
                    }
                }
            }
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
                {-i0|voffset|ioffset|v0= -required -help {DC value}}
                {-ia|vamp|iamp|va= -required -help {AC value}}
                {-freq= -required -help {Frequency of sinusoidal signal}}
                {-td= -help {Time delay}}
                {-theta= -require td -help {Damping factor}}
                {-phi|phase= -require {td theta} -help {Phase of signal}}
                {-ncycles= -require {td theta phase} -help {Number of periods}}
                {-rser= -help {Series resistor value}}
                {-cpar= -help {Parallel capacitor value}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set paramsOrder {v0 va freq td theta phase ncycles}
            lappend params {-posnocheck model sin}
            my ParamsProcess $paramsOrder $arguments params
            dict for {paramName value} $arguments {
                if {($paramName ni $paramsOrder) && ($paramName ni {name np nm})} {
                    if {([llength $value]>1) && ([lindex $value 0] eq {-eq})} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName {*}$value]
                    }
                }
            }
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
                {-i1|v1= -required -help {Initial value}}
                {-i2|v2= -required -help {Pulsed value}}
                {-td1= -required -help {Rise delay time}}
                {-tau1= -required -help {Rise time constant}}
                {-td2= -required -help {Fall delay time}}
                {-tau2= -required -help {Fall time constant}}
                {-rser= -help {Series resistor value}}
                {-cpar= -help {Parallel capacitor value}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set paramsOrder {v1 v2 td1 tau1 td2 tau2}
            lappend params {-posnocheck model exp}
            my ParamsProcess $paramsOrder $arguments params
            dict for {paramName value} $arguments {
                if {($paramName ni $paramsOrder) && ($paramName ni {name np nm})} {
                    if {([llength $value]>1) && ([lindex $value 0] eq {-eq})} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName {*}$value]
                    }
                }
            }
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
                {-seq= -required -help {Sequence of pwl points in form {t0 i0 t1 i1 t2 i2 t3 i3 ...}}}
                {-rser= -help {Series resistor value}}
                {-cpar= -help {Parallel capacitor value}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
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
            foreach paramName {rser cpar} {
                if {[dict exists $arguments $paramName]} {
                    set paramVal [dict get $arguments $paramName]
                    if {([llength $paramVal]>1) && ([lindex $paramVal 0] eq {-eq})} {
                        lappend paramList [list -eq $paramName [lindex $paramVal 1]]
                    } else {
                        lappend paramList [list $paramName {*}$paramVal]
                    }
                }
            }
            set paramList [linsert $paramList 0 {-posnocheck model pwl}]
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
                {-i0|voff|ioff|v0= -required -help {Initial value}}
                {-ia|vamp|iamp|va= -required -help {Pulsed value}}
                {-fcar|fc= -required -help {Carrier frequency}}
                {-mdi= -required -help {Modulation index}}
                {-fsig|fs= -required -help {Signal frequency}}
                {-rser= -help {Series resistor value}}
                {-cpar= -help {Parallel capacitor value}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            set paramsOrder {v0 va fc mdi fs}
            lappend params {-posnocheck model sffm}
            my ParamsProcess $paramsOrder $arguments params
            dict for {paramName value} $arguments {
                if {($paramName ni $paramsOrder) && ($paramName ni {name np nm})} {
                    if {([llength $value]>1) && ([lindex $value 0] eq {-eq})} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName {*}$value]
                    }
                }
            }
            next $type[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    oo::class create Vdc {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::dc
        constructor {args} {
            # Creates object of class `Vdc` that describes simple constant voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -dc value - DC voltage value
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Vxxx n+ n- <voltage> [Rser=<value>] [Cpar=<value>]
            # ```
            # Example of class initialization:
            # ```
            # Vdc new 1 netp netm -dc 10 -rser 0.001
            # ```
            # Synopsis: name np nm -dc value ?-rser value? ?-cpar value?
            next v {*}$args
        }
    }

    oo::class create Vac {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::ac
        constructor {args} {
            # Creates object of class `Vac` that describes ac voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -dc value - DC voltage value, default 0
            #  -ac value - AC voltage value
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Vxxx n+ n- <voltage> AC=<amplitude> [Rser=<value>] [Cpar=<value>]
            # ```
            # Example of class initialization:
            # ```
            # Vac new 1 netp netm -ac 10 -cpar 1e-9
            # ```
            # Synopsis: name np nm -ac value ?-dc value? ?-rser value? ?-cpar value?
            next v {*}$args
        }
    }

    oo::class create Vpulse {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::pulse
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
            #  -pw value - width of pulse, alias `-ton`
            #  -per value - period time, alias `-tper`
            #  -npulses value - number of pulses, optional, alias `-ncycles`
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Vxxx n+ n- PULSE(V1 V2 Tdelay Trise Tfall Ton Tperiod Ncycles)
            # ```
            # Example of class initialization:
            # ```
            # Vpulse new 1 net1 net2 -low 0 -high 1 -td {-eq td} -tr 1e-9 -tf 1e-9 -pw 10e-6 -per 20e-6 -npulses {-eq np}
            # ```
            # Synopsis: name np nm -low|voff value -high|von value -td value -tr value -tf value -pw|ton value
            #   -per|tper value ?-np|ncycles value? ?-rser value? ?-cpar value?
            next v {*}$args
        }
    }

    oo::class create Vsin {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::sin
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
            #  -phase value - phase of signal, optional, requires `-td` and `-theta`, alias `-phi`
            #  -ncycles value - number of cycles, optional, requires `-td`, `-theta` and `-phase`
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Vxxx n+ n- SINE(Voffset Vamp Freq Td Theta Phi Ncycles)
            # ```
            # Example of class initialization:
            # ```
            # Vsin new 1 net1 net2 -v0 0 -va 2 -freq {-eq freq} -td 1e-6 -theta {-eq theta}
            # ```
            # Synopsis: name np nm -v0|voffset value -va|vamp value -freq value ?-td value ?-theta value
            #   ?-phase|phi value ?-ncycles value???? ?-rser value? ?-cpar value?
            next v {*}$args
        }
    }

    oo::class create Vexp {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::exp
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
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Vxxx n+ n- EXP(V1 V2 Td1 Tau1 Td2 Tau2)
            # ```
            # Example of class initialization:
            # ```
            # Vexp new 1 net1 net2 -v1 0 -v2 1 -td1 1e-9 -tau1 1e-9 -td2 {-eq td2} -tau2 10e-6
            # ```
            # Synopsis: name np nm -v1 value -v2 value -td1 value -tau1 value -td2 value -tau2 value
            #   ?-rser value? ?-cpar value?
            next v {*}$args
        }
    }

    oo::class create Vpwl {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::pwl
        constructor {args} {
            # Creates object of class `Vpwl` that describes piece-wise voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -seq list - sequence of pwl points in form `{t0 v0 t1 v1 t2 v2 t3 v3 ...}`
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Vxxx n+ n- PWL(t1 v1 t2 v2 t3 v3...)
            # ```
            # Example of class initialization:
            # ```
            # Vpwl new 1 np nm -seq {0 0 {-eq t1} 1 2 2 3 3 4 4}
            # ```
            # Synopsis: name np nm -seq list ?-rser value? ?-cpar value?
            next v {*}$args
        }
    }

    oo::class create Vsffm {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::sffm
        constructor {args} {
            # Creates object of class `Vsffm` that describes single-frequency FM voltage source.
            #  name - name of the device without first-letter designator V
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -v0 value - initial value, aliases: `-voff`, `-i0`, `-ioff`
            #  -va value - pulsed value, aliases: `-vamp`, `-ia`, `-iamp`
            #  -fc value - carrier frequency, alias `-fcar`
            #  -mdi value - modulation index
            #  -fs value - signal frequency, alias `-fsig`
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Vxxx n+ n- SFFM(Voff Vamp Fcar MDI Fsig)
            # ```
            # Example of class initialization:
            # ```
            # Vsin new 1 net1 net2 -v0 0 -va 1 -fc {-eq freq} -mdi 0 -fs 1e3
            # ```
            # Synopsis: name np nm -v0|voff value -va|vamp value -fc|fcar value -mdi value -fs|fsig value
            #   ?-rser value? ?-cpar value?
            next v {*}$args
        }
    }

    oo::class create Idc {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::dc
        constructor {args} {
            # Creates object of class `Idc` that describes simple constant current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -dc value - DC current value
            # ```
            # Ixxx n+ n- <current>
            # ```
            # Example of class initialization:
            # ```
            # Idc new 1 netp netm -dc 10
            # ```
            # Synopsis: name np nm -dc value
            if {({-rser} in $args) || ({-cpar} in $args)} {
                return -code error {Current source doesn't support rser and cpar parameters}
            }
            next i {*}$args
        }
    }

    oo::class create Iac {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::ac
        constructor {args} {
            # Creates object of class `Iac` that describes ac current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -dc value - DC current value, default 0
            #  -ac value - AC current value
            # ```
            # Ixxx n+ n- <current> AC=<amplitude>
            # ```
            # Example of class initialization:
            # ```
            # Iac new 1 netp netm -ac 10
            # ```
            # Synopsis: name np nm -ac value ?-dc value?
            if {({-rser} in $args) || ({-cpar} in $args)} {
                return -code error {Current source doesn't support rser and cpar parameters}
            }
            next i {*}$args
        }
    }

    oo::class create Ipulse {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::pulse
        constructor {args} {
            # Creates object of class `Ipulse` that describes pulse current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -low value - low value, aliases: `-voff`, `-ioff`
            #  -high value - high value, aliases: `-von, `-ion`
            #  -td value - time delay
            #  -tr value - rise time
            #  -tf value - fall time
            #  -pw value - width of pulse, alias `-ton`
            #  -per value - period time, alias `-tper`
            #  -npulses value - number of pulses, optional, alias `-ncycles`
            # ```
            # Ixxx n+ n- PULSE(Ioff Ion Tdelay Trise Tfall Ton Tperiod Ncycles)
            # ```
            # Example of class initialization:
            # ```
            # Ipulse new 1 net1 net2 -low 0 -high 1 -td {-eq td} -tr 1e-9 -tf 1e-9 -pw 10e-6 -per 20e-6 -npulses {-eq np}
            # ```
            # Synopsis: name np nm -low|ioff value -high|ion value -td value -tr value -tf value -pw|ton value
            #   -per|tper value ?-np|ncycles value?
            if {({-rser} in $args) || ({-cpar} in $args)} {
                return -code error {Current source doesn't support rser and cpar parameters}
            }
            next i {*}$args
        }
    }

    oo::class create Isin {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::sin
        constructor {args} {
            # Creates object of class `Isin` that describes sinusoidal current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -v0 value - DC shift value, aliases: `-voffset`, `-v0`, `-ioffset`
            #  -va value - amplitude value, aliases: `-vamp`, `-va`, `-iamp`
            #  -freq value - frequency of sinusoidal signal
            #  -td value - time delay, optional
            #  -theta value - damping factor, optional, requires `-td`
            #  -phase value - phase of signal, optional, requires `-td` and `-theta`, alias `-phi`
            #  -ncycles value - number of cycles, optional, requires `-td`, `-theta` and `-phase`
            # ```
            # Ixxx n+ n- SINE(Ioffset Iamp Freq Td Theta Phi Ncycles)
            # ```
            # Example of class initialization:
            # ```
            # Isin new 1 net1 net2 -v0 0 -va 2 -freq {-eq freq} -td 1e-6 -theta {-eq theta}
            # ```
            # Synopsis: name np nm -i0|ioffset value -ia|iamp value -freq value ?-td value ?-theta value
            #   ?-phase|phi value ?-ncycles value????
            if {({-rser} in $args) || ({-cpar} in $args)} {
                return -code error {Current source doesn't support rser and cpar parameters}
            }
            next i {*}$args
        }
    }

    oo::class create Iexp {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::exp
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
            # ```
            # Ixxx n+ n- EXP(I1 I2 Td1 Tau1 Td2 Tau2)
            # ```
            # Example of class initialization:
            # ```
            # Iexp new 1 net1 net2 -i1 0 -i2 1 -td1 1e-9 -tau1 1e-9 -td2 {-eq td2} -tau2 10e-6
            # ```
            # Synopsis: name np nm -i1 value -i2 value -td1 value -tau1 value -td2 value -tau2 value
            if {({-rser} in $args) || ({-cpar} in $args)} {
                return -code error {Current source doesn't support rser and cpar parameters}
            }
            next i {*}$args
        }
    }

    oo::class create Ipwl {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::pwl
        constructor {args} {
            # Creates object of class `Ipwl` that describes piece-wise current source.
            #  name - name of the device without first-letter designator I
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -seq list - sequence of pwl points in form `{t0 v0 t1 v1 t2 v2 t3 v3 ...}`
            #  -rser value - series resistor value, optional
            #  -cpar value - parallel capacitor value, optional
            # ```
            # Ixxx n+ n- PWL(t1 i1 t2 i2 t3 i3...)
            # ```
            # Example of class initialization:
            # ```
            # Ipwl new 1 np nm -seq {0 0 {-eq t1} 1 2 2 3 3 4 4}
            # ```
            # Synopsis: name np nm -seq list
            if {({-rser} in $args) || ({-cpar} in $args)} {
                return -code error {Current source doesn't support rser and cpar parameters}
            }
            next i {*}$args
        }
    }

    oo::class create Isffm {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Ltspice::Sources::sffm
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
            # ```
            # Ixxx n+ n- SFFM(Ioff Iamp Fcar MDI Fsig)
            # ```
            # Example of class initialization:
            # ```
            # Isin new 1 net1 net2 -i0 0 -ia 1 -fc {-eq freq} -mdi 0 -fs 1e3
            # ```
            # Synopsis: name np nm -i0|ioff value -ia|iamp value -fc|fcar value -mdi value -fs|fsig value
            if {({-rser} in $args) || ({-cpar} in $args)} {
                return -code error {Current source doesn't support rser and cpar parameters}
            }
            next i {*}$args
        }
    }

    oo::class create Vccs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::Vccs
    }

    # alias for Vccs class
    oo::class create G {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Vccs
    }

    oo::class create Vcvs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::Vcvs
    }

    # alias for Vcvs class
    oo::class create E {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Vcvs
    }

    oo::class create Cccs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::Cccs
    }

    # alias for Cccs class
    oo::class create F {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Cccs
    }

    oo::class create Ccvs {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Sources::Ccvs
    }

    # alias for Ccvs class
    oo::class create H {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Ccvs
    }

    oo::class create BehaviouralSource {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `BehaviouralSource` that describes behavioural source.
            #  name - name of the device without first-letter designator B
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -i value - current expression
            #  -v value - voltage expression
            #  -ic value - initial condition
            #  -tripdv value - voltage control step rejection
            #  -tripdt value - voltage control time step rejection
            # ```
            # Bnnn n001 n002 V=<expression> [ic=<value>]
            # + [tripdv=<value>] [tripdt=<value>]
            # + [laplace=<expression> [window=<time>]
            # + [nfft=<number>] [mtol=<number>]]
            # ```
            # ```
            #  Bnnn n001 n002 I=<expression> [ic=<value>]
            # + [tripdv=<value>] [tripdt=<value>] [Rpar=<value>]
            # + [laplace=<expression> [window=<time>]
            # + [nfft=<number>] [mtol=<number>]]
            # ```
            # Example of class initialization:
            # ```
            # BehaviouralSource new 1 netp netm -v "V(a)+V(b)+pow(V(c),2)"
            # ```
            # Synopsis: name np nm -v value ?-ic value? ?-tripdv value -tripdt value? ?-laplace value
            #   ?-window value? ?-nfft value? ?-mtol value??
            # Synopsis: name np nm -i value ?-ic value? ?-tripdv value -tripdt value? ?-laplace value
            #   ?-window value? ?-nfft value? ?-mtol value??
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class 'BehaviouralSource' that describes\
                                                                  behavioural source} {
                {-i= -forbid {v} -help {Current expression}}
                {-v= -forbid {i} -help {Voltage expression}}
                {-ic= -help {Initial condition}}
                {-tripdv= -require tripdt -help {Voltage control step rejection}}
                {-tripdt= -require tripdv -help {Voltage control time step rejection}}
                {-laplace= -help {Laplace equation}}
                {-window= -require laplace}
                {-nfft= -require laplace}
                {-mtol= -require laplace}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            if {[dict exists $arguments i]} {
                lappend params [list -eq i [dict get $arguments i]]
            } elseif {[dict exists $arguments v]} {
                lappend params [list -eq v [dict get $arguments v]]
            } else {
                return -code error {Equation must be specified as argument to -i or -v}
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {i v name np nm}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next b[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for BehaviouralSource class
    oo::class create B {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass BehaviouralSource
    }
}


namespace eval ::SpiceGenTcl::Ltspice::SemiconductorDevices {

    oo::class create Diode {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Diode` that describes semiconductor diode device.
            #  name - name of the device without first-letter designator D
            #  np - name of node connected to positive pin
            #  nm - name of node connected to negative pin
            #  -model value - name of the model
            #  -area value - area scale factor, optional
            #  -m value - number of parallel devices, optional
            #  -n value - number of series devices, optional
            #  -temp value - device temperature, optional
            #  -off - initial state, optional
            # ```
            # Dnnn anode cathode <model> [area] [off] [m=<val>] [n=<val>] [temp=<value>]
            # ```
            # Example of class initialization:
            # ```
            # Diode new 1 netp netm -model diomod -area 1e-6
            # ```
            # Synopsis: name np nm -model value ?-area value? ?-off? ?-m value? ?-n value? ?-temp value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class 'Diode' that describes diode} {
                {-model= -required -help {Name of the model}}
                {-area= -help {Area scale factor}}
                {-off -boolean -help {Initial state}}
                {-m= -help {Multiplier of area and perimeter}}
                {-n= -help {Number of series devices}}
                {-temp= -help {Device temperature}}
                {name -help {Name of the device without first-letter designator}}
                {np -help {Name of node connected to positive pin}}
                {nm -help {Name of node connected to negative pin}}
            }]
            lappend params [list -posnocheck model [dict get $arguments model]]
            if {[dict exists $arguments area]} {
                set areaVal [dict get $arguments area]
                if {([llength $areaVal]>1) && ([lindex $areaVal 0] eq {-eq})} {
                    lappend params [list -poseq area [lindex $areaVal 1]]
                } else {
                    lappend params [list -pos area $areaVal]
                }
            }
            if {[dict get $arguments off]==1} {
                lappend params {-sw off}
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {model area off name np nm}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next d[dict get $arguments name] [my FormPinNodeList $arguments {np nm}] $params
        }
    }

    # alias for Diode class
    oo::class create D {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Diode
    }

    oo::class create Bjt {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Bjt` that describes semiconductor bipolar junction transistor device.
            #  name - name of the device without first-letter designator Q
            #  nc - name of node connected to collector pin
            #  nb - name of node connected to base pin
            #  ne - name of node connected to emitter pin
            #  -model value - name of the model
            #  -area value - scale factor, optional
            #  -m value - multiplier of area and perimeter, optional
            #  -temp value - device temperature, optional
            #  -ns value - name of node connected to substrate pin, optional
            # ```
            # Qxxx Collector Base Emitter [Substrate ] model [area] [off] [temp=<T>]
            # ```
            # Example of class initialization:
            # ```
            # Bjt new 1 netc netb nete -model bjtmod -ns nets -area 1e-3
            # ```
            # Synopsis: name nc nb ne -model value ?-ns value? ?-area value? ?-m value?  ?-temp value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class 'Bjt' that describes semiconductor\
                                                                  bipolar junction transistor device} {
                {-model= -required -help {Name of the model}}
                {-area= -help {Emitter scale factor}}
                {-off -boolean}
                {-m= -help {Multiplier of area and perimeter}}
                {-temp= -help {Device temperature}}
                {-ns= -help {Name of node connected to substrate pin}}
                {name -help {Name of the device without first-letter designator}}
                {nc -help {Name of node connected to collector pin}}
                {nb -help {Name of node connected to base pin}}
                {ne -help {Name of node connected to emitter pin}}
            }]
            lappend params [list -posnocheck model [dict get $arguments model]]
            if {[dict exists $arguments area]} {
                set areaVal [dict get $arguments area]
                if {([llength $areaVal]>1) && ([lindex $areaVal 0] eq {-eq})} {
                    lappend params [list -poseq area [lindex $areaVal 1]]
                } else {
                    lappend params [list -pos area $areaVal]
                }
            }
            if {[dict get $arguments off]==1} {
                lappend params {-sw off}
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {model area off ns name nc nb ne}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            set pinList [my FormPinNodeList $arguments {nc nb ne}]
            if {[dict exists $arguments ns]} {
                lappend pinList [list ns [dict get $arguments ns]]
            }
            next q[dict get $arguments name] $pinList $params
        }
    }

    # alias for Bjt class
    oo::class create Q {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Bjt
    }

    oo::class create Jfet {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Jfet` that describes semiconductor junction FET device.
            #  name - name of the device without first-letter designator J
            #  nd - name of node connected to drain pin
            #  ng - name of node connected to gate pin
            #  ns - name of node connected to source pin
            #  -model value - name of the model
            #  -area value - emitter scale factor, optional
            #  -temp value - device temperature, optional
            #  -m value - parallel device multiplier, optional
            #  -off - initial state, optional
            # ```
            # JXXXXXXX nd ng ns mname  <area> <off> <temp =t>
            # ```
            # Example of class initialization:
            # ```
            # Jfet new 1 netd netg nets -model jfetmod -area {-eq area*2} -temp 25
            # ```
            # Synopsis: name nd ng ns -model value ?-area value? ?-off? ?-temp value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class 'Jfet' that describes semiconductor\
                                                                  junction FET device} {
                {-model= -required}
                {-area= -help {Scale factor}}
                {-m= -help {Parallel device multiplier}}
                {-off -boolean -help {Initial state}}
                {-temp= -help {Device temperature}}
                {name -help {Name of the device without first-letter designator}}
                {nd -help {Name of node connected to drain pin}}
                {ng -help {Name of node connected to gate pin}}
                {ns -help {Name of node connected to source pin}}
            }]
            lappend params [list -posnocheck model [dict get $arguments model]]
            if {[dict exists $arguments area]} {
                set areaVal [dict get $arguments area]
                if {([llength $areaVal]>1) && ([lindex $areaVal 0] eq {-eq})} {
                    lappend params [list -poseq area [lindex $areaVal 1]]
                } else {
                    lappend params [list -pos area $areaVal]
                }
            }
            if {[dict get $arguments off]==1} {
                lappend params {-sw off}
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {model area off name nd ng ns}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next j[dict get $arguments name] [my FormPinNodeList $arguments {nd ng ns}] $params
        }
    }

    # alias for Jfet class
    oo::class create J {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Jfet
    }

    oo::class create Mesfet {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Mesfet` that describes semiconductor MESFET device.
            #  name - name of the device without first-letter designator Z
            #  nd - name of node connected to drain pin
            #  ng - name of node connected to gate pin
            #  ns - name of node connected to source pin
            #  -model value - name of the model
            #  -area value - emitter scale factor, optional
            #  -m value - parallel device multiplier, optional
            #  -temp value - device temperature, optional
            #  -off - initial state, optional
            # ```
            # ZXXXXXXX ND NG NS MNAME <AREA> <OFF> <IC=VDS,VGS>
            # ```
            # Example of class initialization:
            # ```
            # Mesfet new 1 netd netg nets -model mesfetmod -area {-eq area*2}
            # ```
            # Synopsis: name nd ng ns -model value ?-area value? ?-off? ?-ic \{value value\} ?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class 'Mesfet' that describes\
                                                                  semiconductor junction FET device} {
                {-model= -required -help {Name of the model}}
                {-area= -help {Scale factor}}
                {-m= -help {Parallel device multiplier}}
                {-off -boolean -help {Initial state}}
                {-temp= -help {Device temperature}}
                {name -help {Name of the device without first-letter designator}}
                {nd -help {Name of node connected to drain pin}}
                {ng -help {Name of node connected to gate pin}}
                {ns -help {Name of node connected to source pin}}
            }]
            lappend params [list -posnocheck model [dict get $arguments model]]
            if {[dict exists $arguments area]} {
                set areaVal [dict get $arguments area]
                if {([llength $areaVal]>1) && ([lindex $areaVal 0] eq {-eq})} {
                    lappend params [list -poseq area [lindex $areaVal 1]]
                } else {
                    lappend params [list -pos area $areaVal]
                }
            }
            if {[dict get $arguments off]==1} {
                lappend params {-sw off}
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {model area off name nd ng ns}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            next z[dict get $arguments name] [my FormPinNodeList $arguments {nd ng ns}] $params

        }
    }

    # alias for Mesfet class
    oo::class create Z {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Mesfet
    }

    oo::class create Mosfet {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Device
        constructor {args} {
            # Creates object of class `Mosfet` that describes semiconductor MOSFET device.
            #  name - name of the device without first-letter designator M
            #  nd - name of node connected to drain pin
            #  ng - name of node connected to gate pin
            #  ns - name of node connected to source pin
            #  -model value - name of the model
            #  -m value - multiplier, optional
            #  -l value - length of channel, optional
            #  -w value - width of channel, optional
            #  -area value - area of VDMOS device, optional
            #  -ad value - diffusion area of drain, optional, forbid `-nrd`, require `-n4`
            #  -as value - diffusion area of source, optional, forbid `-nrs`, require `-n4`
            #  -pd value - perimeter area of drain, optional, require `-n4`
            #  -ps value - perimeter area of source, optional, require `-n4`
            #  -nrd value - equivalent number of squares of the drain diffusions, forbid `-ad`, require `-n4`
            #  -nrs value - equivalent number of squares of the source diffusions, forbid `-as`, require `-n4`
            #  -temp value - device temperature
            #  -ic value - initial conditions for vds, vgs and vbs, in form of three element list, optional, require
            #    `-n4`
            #  -off - initial state, optional
            #  -n4 value - name of substrate node
            #  -n5 value - name of 5th node, require `-n4`, optional
            #  -n6 value - name of 6th node, require `-n5`, optional
            #  -n7 value - name of 7th node, require `-n6`, optional
            #  -custparams list - key that collects all arguments at the end of device definition, to provide an ability
            #  to add custom parameters in form `-custparams param1 param1Val param2 {-eq param2eq} param3 param3Val
            #  ...` Must be specified after all others options. Optional.
            # ```
            # Mxxx Nd Ng Ns Nb <model> [m=<value>] [L=<len>]
            # + [W=<width>] [AD=<area>] [AS=<area>]
            # + [PD=<perim>] [PS=<perim>] [NRD=<value>]
            # + [NRS=<value>] [off] [IC=<Vds, Vgs, Vbs>]
            # + [temp=<T>]
            # ```
            # ```
            # Mxxx Nd Ng Ns <model> [L=<len>] [W=<width>]
            # + [area=<value>] [m=<value>] [off]
            # + [temp=<T>]
            # ```
            # Example of class initialization:
            # ```
            # Mosfet new 1 netd netg nets -model mosfetmod -l 1e-6 -w 10e-3 -n4 netsub -n5 net5
            # ```
            # Synopsis: name nd ng ns -model value -n4|nb value ?-n5 value ?-n6 value ?-n7 value???
            #   ?-m value? ?-l value? ?-w value? ?-ad value|-nrd value? ?-as value|-nrs value? ?-temp value? ?-off?
            #   ?-pd value? ?-ps value? ?-ic \{value value value\}?
            #   ?-custparams param1 \{?-eq|-poseq|-posnocheck|-pos|-nocheck? param1Val\} ...?
            # Synopsis: name nd ng ns -model value ?-m value? ?-l value? ?-w value?
            #    ?-temp value? ?-off? ?-custparams param1 \{?-eq|-poseq|-posnocheck|-pos|-nocheck? param1Val\} ...?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -pfirst -help {Creates object of class `Mosfet` that describes\
                                                                  semiconductor MOSFET device} {
                {-model= -required -help {Name of the model}}
                {-m= -help Multiplier}
                {-l= -help {Length of channel}}
                {-w= -help {Width of channel}}
                {-ad= -forbid {nrd} -help {Diffusion area of drain}}
                {-as= -forbid {nrs} -help {Diffusion area of source}}
                {-pd= -help {Perimeter area of drain}}
                {-ps= -help {Perimeter area of source}}
                {-nrd= -forbid {ad} -help {Equivalent number of squares of the drain diffusions}}
                {-nrs= -forbid {as} -help {Equivalent number of squares of the source diffusions}}
                {-temp= -help {Device temperature}}
                {-off -boolean -help {Initial state}}
                {-ic= -validate {[llength $arg]==3} -require n4 -help {Initial conditions for vds, vgs and vbs, in form\
                                                                               of three element list}}
                {-n4= -help {Name of 4th node}}
                {-n5= -require {n4} -help {Name of 5th node}}
                {-n6= -require {n5} -help {Name of 6th node}}
                {-n7= -require {n7} -help {Name of 7th node}}
                {-custparams -catchall -help {Key that collects all arguments at the end of device definition, to\
                                                      provide an ability to add custom parameters in form\
                                                      '-custparams param1 param1Val param2 {-eq param2eq} param3\
                                                      param3Val ...'}}
                {name -help {Name of the device without first-letter designator}}
                {nd -help {Name of node connected to drain pin}}
                {ng -help {Name of node connected to gate pin}}
                {ns -help {Name of node connected to source pin}}
            }]
            lappend params [list -posnocheck model [dict get $arguments model]]
            if {[dict get $arguments off]==1} {
                lappend params {-sw off}
            }
            if {[dict exists $arguments ic]} {
                lappend params [list -nocheck ic [join [dict get $arguments ic] ,]]
            }
            dict for {paramName value} $arguments {
                if {$paramName ni {model off ic n4 n5 n6 n7 custparams name nd ng ns}} {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            if {[dict get $arguments custparams] ne {}} {
                if {[llength [dict get $arguments custparams]]%2!=0} {
                    return -code error {Custom parameters list must be even length}
                }
                set custParamDict [dict create {*}[dict get $arguments custparams]]
                dict for {paramName value} $custParamDict {
                    if {[lindex $value 0] eq {-eq}} {
                        lappend params [list -eq $paramName [lindex $value 1]]
                    } else {
                        lappend params [list $paramName $value]
                    }
                }
            }
            set pinList [my FormPinNodeList $arguments {nd ng ns}]
            if {[dict exists $arguments n4]} {
                lappend pinList [list n4 [dict get $arguments n4]]
                if {[dict exists $arguments n5]} {
                    lappend pinList [list n5 [dict get $arguments n5]]
                    if {[dict exists $arguments n6]} {
                        lappend pinList [list n6 [dict get $arguments n6]]
                        if {[dict exists $arguments n7]} {
                            lappend pinList [list n7 [dict get $arguments n7]]
                        }
                    }
                }
            }
            next m[dict get $arguments name] $pinList $params
        }
    }

    # alias for Mosfet class
    oo::class create M {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass Mosfet
    }
}
