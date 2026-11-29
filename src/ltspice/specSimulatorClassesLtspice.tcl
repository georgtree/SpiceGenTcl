#  .|'''.|            ||                   ..|'''.|                   |''||''|         '||'
#  ||..  '  ... ...  ...    ....    ....  .|'     '    ....  .. ...      ||      ....   ||
#   ''|||.   ||'  ||  ||  .|   '' .|...|| ||    .... .|...||  ||  ||     ||    .|   ''  ||
# .     '||  ||    |  ||  ||      ||      '|.    ||  ||       ||  ||     ||    ||       ||
# |'....|'   ||...'  .||.  '|...'  '|...'  ''|...'|   '|...' .||. ||.   .||.    '|...' .||.
#            ||
#           ''''
# specSimulatorClassesLtspice.tcl
# Describes LTspice simulators classes
#
# Copyright (c) 2024 George Yashin, georgtree@gmail.com
#
# MIT License
# See the file "LICENSE.txt" for information on usage and redistribution
# of this file, and for a DISCLAIMER OF ALL WARRANTIES.

namespace eval ::SpiceGenTcl::Ltspice::Simulators {

    namespace export Batch BatchLiveLog

    oo::configurable create Batch {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        # this class represent batch simulation of LTspice
        superclass ::SpiceGenTcl::Simulator
        property log -get {
            if {[info exists log]} {
                return $log
            } else {
                return -code error "Log does not exists for simulator '[my configure -name]'"
            }
        }
        variable log
        property data
        variable data
        # location at which input netlist is stored and all output files will be saved
        property runlocation
        variable runlocation
        # the name of last ran file
        variable LastRunFileName
        constructor {args} {
            # Creates batch ngspice simulator that can be attached to top-level `Circuit`.
            #  name - name of simulator object
            #  runLocation - location at which input netlist is stored and all output files will be saved, default is
            #   current directory
            #  -nocleanup - if provided, retains RawFile object from the previous simulation
            argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -help {Creates batch ngspice simulator that can be attached to top-level 'Circuit'} {
                {name -help {Name of simulator object}}
                {runLocation -optional -default . -help {Location at which input netlist is stored and all output files\
                                                                 will be saved}}
                {-nocleanup -boolean -help {Retain RawFile object from previous simulation}}
            }
            my configure -name $name
            my variable Command
            global tcl_platform
            global env
            if {[string match -nocase *linux* $tcl_platform(os)]} {
                set Command [list wine $env(LTSPICE_PREFIX)]
            } elseif {[string match -nocase {*windows nt*} $tcl_platform(os)]} { ##nagelfar nocover
                set Command LTspice
            }
            my configure -runlocation $runLocation -nocleanup $nocleanup
        }
        method runAndRead {args} {
            # Runs netlist circuit file.
            #  circuitStr - top-level netlist string
            #  -nodelete - flag to forbid simulation file deletion
            #  -vector - flag to enable RBC vector storage
            # Synopsis: circuitStr ?-nodelete? ?-vector?
            argparse -pfirst -help {Runs netlist circuit file} {
                {circuitStr -help {Top-level netlist string}}
                {-nodelete -help {Flag to forbid simulation file deletion}}
                {-vector -boolean -help {Flag to enable RBC vector storage}}
            }
            my variable Command
            global tcl_platform
            set firstLine [lindex [split $circuitStr \n] 0]
            set runLocation [my configure -runlocation]
            set cirFile [open [file join $runLocation ${firstLine}.cir] w+]
            puts $cirFile $circuitStr
            close $cirFile
            set rawFileName [file join $runLocation ${firstLine}.raw]
            set logFileName [file join $runLocation ${firstLine}.log]
            set cirFileName [file join $runLocation ${firstLine}.cir]
            # Wine may write diagnostics to stderr even when LTspice succeeds. Merge
            # diagnostics into the captured output and use the process exit status.
            # Discard stale results so a failed run cannot read a previous simulation.
            file delete -force -- $rawFileName $logFileName
            if {[catch {exec {*}$Command -b $cirFileName 2>@1} diagnostics options]} {
                return -options $options "LTspice failed: $diagnostics"
            }
            foreach resultFile [list $rawFileName $logFileName] {
                if {![file isfile $resultFile] || [file size $resultFile] == 0} {
                    error "LTspice produced no data in '$resultFile': $diagnostics"
                }
            }
            set LastRunFileName $firstLine
            my readLog
            my readData $vector
            if {![info exists nodelete]} {
                file delete -- $rawFileName
                file delete -- $logFileName
                file delete -- $cirFileName
                if {[file exists [file join $runLocation ${firstLine}.op.raw]]} {
                    file delete -- [file join $runLocation ${firstLine}.op.raw]
                }
            }
        }
        method readLog {args} {
            # Reads log file of last simulation and save it's content to Log variable.
            argparse -help {Reads log file of last simulation and save it's content to Log variable} {}
            set logFile [open [file join [my configure -runlocation] ${LastRunFileName}.log] r+]
            set log [read $logFile]
            close $logFile
            return
        }
        method readData {args} {
            # Reads raw data file, create RawFile object and return it's reference name.
            #  vector - flag to enable RBC vector storage
            # Synopsis: ?vector?
            argparse -help {Reads raw data file, create RawFile object and return it's reference name} {
                {vector -optional -default 0 -help {Flag to enable RBC vector storage}}
            }
            my variable data
            if {[info exists data]} {
                set previousRawFile $data
            }
            if {$vector} {
                set data [::SpiceGenTcl::RawFile new -vector [file join [my configure -runlocation]\
                                                              ${LastRunFileName}.raw] * ltspice]
            } else {
                set data [::SpiceGenTcl::RawFile new [file join [my configure -runlocation]\
                                                              ${LastRunFileName}.raw] * ltspice]
            }
            if {![my configure -nocleanup] && [info exists previousRawFile] &&\
                        [info object isa object $previousRawFile]} {
                $previousRawFile destroy
            }
            return
        }
    }
}
