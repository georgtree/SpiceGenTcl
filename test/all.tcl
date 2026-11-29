#  .|'''.|            ||                   ..|'''.|                   |''||''|         '||'
#  ||..  '  ... ...  ...    ....    ....  .|'     '    ....  .. ...      ||      ....   ||  
#   ''|||.   ||'  ||  ||  .|   '' .|...|| ||    .... .|...||  ||  ||     ||    .|   ''  ||  
# .     '||  ||    |  ||  ||      ||      '|.    ||  ||       ||  ||     ||    ||       ||  
# |'....|'   ||...'  .||.  '|...'  '|...'  ''|...'|   '|...' .||. ||.   .||.    '|...' .||. 
#            ||                                                                             
#           ''''                                                                            
# all.tcl
# Run all tests of SpiceGenTcl package
#
# Copyright (c) 2024 George Yashin, georgtree@gmail.com
#
# MIT License
# See the file "LICENSE.txt" for information on usage and redistribution
# of this file, and for a DISCLAIMER OF ALL WARRANTIES.

package require tcltest
namespace import ::tcltest::*
package require SpiceGenTcl
set currentDir [file normalize [file dirname [info script]]]
set failed 0
foreach dir {{} ngspice ltspice xyce} {
    configure {*}$argv -testdir [file join $currentDir $dir]
    if {[info exists ::env(SPICEGENTCL_CI)]} {
        # Load in every child interpreter before conditional vector tests are defined.
        configure -load {package require rbc::vector}
    }
    if {[runAllTests]} {
        set failed 1
    }
}
if {[file normalize [info script]] eq [file normalize $::argv0]} {
    exit $failed
}
