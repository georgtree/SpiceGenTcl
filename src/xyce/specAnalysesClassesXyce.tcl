#  .|'''.|            ||                   ..|'''.|                   |''||''|         '||'
#  ||..  '  ... ...  ...    ....    ....  .|'     '    ....  .. ...      ||      ....   ||
#   ''|||.   ||'  ||  ||  .|   '' .|...|| ||    .... .|...||  ||  ||     ||    .|   ''  ||
# .     '||  ||    |  ||  ||      ||      '|.    ||  ||       ||  ||     ||    ||       ||
# |'....|'   ||...'  .||.  '|...'  '|...'  ''|...'|   '|...' .||. ||.   .||.    '|...' .||.
#            ||
#           ''''
# specAnalysesClassesXyce.tcl
# Describes Xyce analyses classes
#
# Copyright (c) 2024 George Yashin, georgtree@gmail.com
#
# MIT License
# See the file "LICENSE.txt" for information on usage and redistribution
# of this file, and for a DISCLAIMER OF ALL WARRANTIES.

namespace eval ::SpiceGenTcl {
    namespace eval Xyce::Analyses {
        namespace export Dc Ac Tran Op Sens
    }
}

namespace eval ::SpiceGenTcl::Xyce::Analyses {


    oo::class create Dc {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Analyses::Dc
    }

    oo::class create Ac {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Analyses::Ac
    }

    oo::class create Sens {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Analysis
        mixin ::SpiceGenTcl::Utility
        constructor {args} {
            # Creates object of class `Sens` that describes SENS ac analysis.
            #  -objfunc value - output expression
            #  -param value - circuit parameter(s)
            #  -name value - name argument, optional
            # ```
            # .SENS objfunc=<output =ession(s)> param=<circuit parameter(s)>
            # ```
            # Example of class initialization:
            # ```
            # Sens new -objfunc "0.5*(V(B)-3.0)**2.0" -param "R1:R,R2:R" -name dc1
            # ```
            # Synopsis: -objfunc value -param value ?-name value?
            set arguments [argparse -synopsiscmd [::SpiceGenTcl::ConstructorSynopsis [self]]\
                    -inline -help {Creates object of class 'Sens' that describes SENS ac analysis} {
                -name=
                {-objfunc= -required -help {Output expression}}
                {-param= -required -help {Circuit parameter(s)}}
            }]
            my NameProcess $arguments [self object]
            lappend params [list -eq objfunc [dict get $arguments objfunc]]
            lappend params [list -nocheck param [dict get $arguments param]]
            ##nagelfar variable name
            next sens $params -name $name
        }
    }

    oo::class create Tran {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Analyses::Tran
    }

    oo::class create Op {
        self mixin -append ::SpiceGenTcl::ConstructorHelp
        superclass ::SpiceGenTcl::Common::Analyses::Op
    }
}
