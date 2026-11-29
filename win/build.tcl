# Native Nmake target implementation. Only core Tcl is needed for install/dist.
namespace eval ::spiceBuild {
    variable root [file dirname [file dirname [file normalize [info script]]]]
    variable version 0.75
}

proc ::spiceBuild::Files {directory {prefix {}}} {
    set result {}
    foreach path [glob -nocomplain -directory $directory * .*] {
        if {[file tail $path] in {. ..}} {continue}
        set name [file join $prefix [file tail $path]]
        if {[file isdirectory $path]} {
            lappend result {*}[Files $path $name]
        } else {
            lappend result $name
        }
    }
    return $result
}

proc ::spiceBuild::RuntimeFiles {} {
    variable root
    # Keep the installed file set identical to TEA_ADD_TCL_SOURCES.
    set f [open [file join $root configure.ac]]
    try {set text [read $f]} finally {close $f}
    if {![regexp {TEA_ADD_TCL_SOURCES\(\[([^]]+)\]\)} $text -> sources]} {
        error {Cannot read runtime file list from configure.ac}
    }
    return [concat $sources pkgIndex.tcl]
}

proc ::spiceBuild::DocFiles {directory} {
    set result {}
    foreach pattern {*.html objects.inv searchindex.js .nojekyll} {
        lappend result {*}[glob -nocomplain -tails -directory $directory $pattern]
    }
    foreach name {_static assets images _images} {
        lappend result {*}[Files [file join $directory $name] $name]
    }
    return $result
}

proc ::spiceBuild::Copy {source destination names} {
    foreach name $names {
        set target [file join $destination $name]
        file mkdir [file dirname $target]
        puts " Install [file join $source $name] $target"
        file copy -force -- [file join $source $name] $target
    }
}

proc ::spiceBuild::EmptyDirectories {directory} {
    if {![file isdirectory $directory]} {return}
    foreach path [glob -nocomplain -directory $directory * .*] {
        if {[file tail $path] in {. ..}} {continue}
        if {[file isdirectory $path]} {EmptyDirectories $path}
    }
    if {[Files $directory] eq {}} {file delete $directory}
}

proc ::spiceBuild::Remove {directory names} {
    foreach name $names {file delete -force -- [file join $directory $name]}
    EmptyDirectories $directory
}

proc ::spiceBuild::Staged {stage destination} {
    if {$stage eq {}} {return $destination}
    set parts [file split $destination]
    if {[file pathtype $destination] ne {relative}} {set parts [lrange $parts 1 end]}
    return [file join $stage {*}$parts]
}

proc ::spiceBuild::Main {target args} {
    variable root
    variable version
    set options [dict create -out [file join $root win build] -docs [file join $root docs]\
        -python python -dist [file join $root win build dist] -name SpiceGenTcl$version\
        -lib C:/Tcl91/lib -docinstall C:/Tcl91/share/SpiceGenTcl$version/doc\
        -man C:/Tcl91/share/man -stage {}]
    set extra {}
    while {[llength $args]} {
        set key [lindex $args 0]
        if {$key eq {--}} {set extra [lrange $args 1 end]; break}
        if {![dict exists $options $key] || [llength $args] < 2} {error "invalid build option: $key"}
        dict set options $key [lindex $args 1]
        set args [lrange $args 2 end]
    }
    set out [file normalize [dict get $options -out]]
    set docs [file normalize [dict get $options -docs]]
    set dist [file normalize [dict get $options -dist]]
    set name [dict get $options -name]
    if {$name in {{} . ..} || [regexp {[/\\:]} $name]} {error {DIST_NAME must be a single directory name}}
    set stage [file join $dist $name]
    set library [Staged [dict get $options -stage] [file join [dict get $options -lib] SpiceGenTcl$version]]
    set docinstall [Staged [dict get $options -stage] [dict get $options -docinstall]]
    set man [Staged [dict get $options -stage] [file join [dict get $options -man] mann]]
    set runtime [RuntimeFiles]
    set manuals [glob -nocomplain -tails -directory $docs *.n]
    switch -- $target {
        all {Copy $root $out $runtime}
        test {
            if {![info exists ::env(TCLLIBPATH)]} {set ::env(TCLLIBPATH) {}}
            set ::env(TCLLIBPATH) [linsert $::env(TCLLIBPATH) 0 $out]
            set saved [pwd]
            try {
                cd $out
                exec [info nameofexecutable] [file join $root test all.tcl] {*}$extra >@stdout 2>@stderr
            } finally {cd $saved}
        }
        doc {
            set ::env(DOC_PYTHON) [dict get $options -python]
            exec [info nameofexecutable] [file join $root docs doc_gen.tcl] {*}$extra >@stdout 2>@stderr
        }
        install-libraries {Copy $root $library $runtime}
        install-doc {
            Copy $docs $docinstall [DocFiles $docs]
            Copy $root $docinstall LICENSE.txt
            Copy $docs $man $manuals
        }
        uninstall-libraries {Remove $library $runtime}
        uninstall-doc {
            Remove $docinstall [concat [DocFiles $docs] LICENSE.txt]
            Remove $man $manuals
        }
        dist - dist-zip {
            file delete -force -- $stage $stage.tar.gz $stage.zip
            # Same prefix-relative installation payload as GNU make dist.
            Copy $root [file join $stage lib SpiceGenTcl$version] $runtime
            Copy $docs [file join $stage share SpiceGenTcl$version doc] [DocFiles $docs]
            Copy $root [file join $stage share SpiceGenTcl$version doc] LICENSE.txt
            Copy $docs [file join $stage share man mann] $manuals
            set tar tar
            if {$::tcl_platform(platform) eq {windows}} {
                set tar [file join $::env(SystemRoot) System32 tar.exe]
            }
            exec $tar -czf $stage.tar.gz -C $stage . >@stdout 2>@stderr
            if {$target eq {dist-zip}} {
                if {$::tcl_platform(platform) eq {windows}} {
                    exec $tar -a -cf $stage.zip -C $stage . >@stdout 2>@stderr
                } else {
                    set saved [pwd]
                    try {cd $stage; exec zip -qr $stage.zip . >@stdout 2>@stderr} finally {cd $saved}
                }
            }
        }
        dist-clean {file delete -force -- $stage $stage.tar.gz $stage.zip}
        clean {Remove $out $runtime}
        doc-clean {
            foreach name {sphinx .doctrees _sources} {file delete -force -- [file join $docs $name]}
        }
        default {error "unknown build target: $target"}
    }
}

if {[file normalize [info script]] eq [file normalize $::argv0]} {
    if {[catch {::spiceBuild::Main {*}$::argv} message]} {
        puts stderr $message
        exit 1
    }
}
