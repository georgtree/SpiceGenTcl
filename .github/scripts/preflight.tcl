# Fail early rather than silently omitting vector or shared-library coverage.
foreach package {SpiceGenTcl argparse tclmeasure tclsimrawreader ngspicetclbridge rbc::vector} {
    puts "$package [package require $package]"
}
set ngspiceCommand [expr {$::tcl_platform(platform) eq {windows} ? "ngspice_con" : "ngspice"}]
foreach simulator [list $ngspiceCommand Xyce] {
    if {[auto_execok $simulator] eq {}} {error "Missing simulator: $simulator"}
}
if {$::tcl_platform(platform) eq {windows}} {
    if {[auto_execok LTspice] eq {}} {error {Missing LTspice}}
} elseif {![info exists ::env(LTSPICE_PREFIX)] || ![file isfile $::env(LTSPICE_PREFIX)]} {
    error {LTSPICE_PREFIX must name the LTspice Windows executable}
}
# Prevent global/runner ngspice preferences from selecting ASCII output.
set f [open .spiceinit w]
puts $f {set filetype=binary}
close $f
foreach {dialect backend} {Ngspice Batch Ngspice Shared Xyce Batch Ltspice Batch} {
    ::SpiceGenTcl::import$dialect
    set circuit [::SpiceGenTcl::Circuit new ci-smoke]
    set sim [::SpiceGenTcl::${dialect}::Simulators::$backend new ci]
    try {
        $circuit add [Vdc new 1 in 0 -dc 1] [R new 1 in out -r 1e3] [R new 2 out 0 -r 2e3]
        $circuit add [Dc new -src v1 -start 0 -stop 1 -incr 1]
        $circuit configure -simulator $sim
        $circuit runAndRead -vector
        set data [$circuit getDataDict]
        set key [expr {$dialect eq {Xyce} ? "out" : "v(out)"}]
        set values [[dict get $data $key] range 0 end]
        if {[llength $values] != 2 || abs([lindex $values end]-2.0/3) > 1e-6} {
            error "$dialect $backend returned incorrect divider data: $values"
        }
        if {$dialect eq {Ngspice} && $backend eq {Shared}} {
            # Keep initialization diagnostics visible even when the numerical
            # smoke test succeeds (for example, optional code model loading).
            foreach message [$sim configure -log] {puts "Shared ngspice: $message"}
        }
        puts "Verified $dialect $backend simulation and RBC output"
    } finally {
        $sim destroy
        $circuit destroy
        ::SpiceGenTcl::forget$dialect
    }
}
