package require ruff
package require fileutil
set docDir [file dirname [file normalize [info script]]]
set projectRoot [file normalize [file join $docDir ..]]
source [file join $docDir doc_include.tcl]
set sourceDir "${docDir}/../src"
source [file join $docDir startPage.ruff]
source [file join $docDir generalInformation.ruff]
source [file join $docDir listOfDevices.ruff]
source [file join $docDir tutorials.ruff]
source [file join $docDir faq.ruff]
source [file join $docDir tips.ruff]
source [file join $docDir advanced.ruff]
source [file join $docDir parser.ruff]
source [file join $docDir .. SpiceGenTcl.tcl]

set packageVersion [package provide SpiceGenTcl]
if {$packageVersion eq {}} {
    return -code error "Package version is empty"
}
set title "Tcl SpiceGenTcl package"

set commonSphinx [list -title $title -sortnamespaces false -pagesplit namespace -recurse false -preamble $startPage\
                    -includesource false -pagesplit namespace -autopunctuate true -compact false -includeprivate false\
                    -product SpiceGenTcl -diagrammer "ditaa --border-width 1" -version $packageVersion\
                    -copyright "George Yashin" -onlyexports true -excludeclasses {^[a-z].*} {*}$::argv]
set commonNroff [list -title $title -sortnamespaces false -pagesplit namespace -recurse false -preamble $startPage\
                         -pagesplit namespace -autopunctuate true -compact false -includeprivate false\
                         -product SpiceGenTcl -diagrammer "ditaa --border-width 1" -version $packageVersion\
                         -copyright "George Yashin" -onlyexports true -excludeclasses {^[a-z].*} {*}$::argv]
set namespaces [list "::List of devices" ::FAQ ::Tutorials ::Tips ::Advanced ::Parser ::SpiceGenTcl\
                        ::SpiceGenTcl::Common::BasicDevices ::SpiceGenTcl::Common::Analyses\
                        ::SpiceGenTcl::Common::Sources ::SpiceGenTcl::Ngspice ::SpiceGenTcl::Ngspice::BasicDevices\
                        ::SpiceGenTcl::Ngspice::Sources ::SpiceGenTcl::Ngspice::SemiconductorDevices\
                        ::SpiceGenTcl::Ngspice::Analyses ::SpiceGenTcl::Ngspice::Simulators\
                        ::SpiceGenTcl::Ngspice::Misc ::SpiceGenTcl::Xyce::BasicDevices ::SpiceGenTcl::Xyce::Sources\
                        ::SpiceGenTcl::Xyce::SemiconductorDevices ::SpiceGenTcl::Xyce::Analyses\
                        ::SpiceGenTcl::Xyce::Simulators ::SpiceGenTcl::Ltspice::BasicDevices\
                        ::SpiceGenTcl::Ltspice::Sources ::SpiceGenTcl::Ltspice::SemiconductorDevices\
                        ::SpiceGenTcl::Ltspice::Analyses ::SpiceGenTcl::Ltspice::Simulators]
set namespacesNroff $namespaces

foreach ns $namespaces {
    set preambleVar "${ns}::_ruff_preamble"
    if {[info exists $preambleVar]} {
        set $preambleVar [::docgen::expandIncludes [set $preambleVar] $projectRoot]
    }
}

ruff::document $namespaces -outdir $docDir -format sphinx -outfile SpiceGenTcl.rst -outdir [file join $docDir sphinx]\
        {*}$commonSphinx
ruff::document $namespacesNroff -outdir $docDir -format nroff -outfile SpiceGenTcl.n {*}$commonNroff


::fileutil::appendToFile [file join $docDir sphinx conf.py] {
extensions = list(dict.fromkeys(globals().get("extensions", []) + [
    "sphinx_rtd_theme",
    "sphinx.ext.githubpages",
]))
suppress_warnings = [
    "image.not_readable",
]
html_theme = "sphinx_rtd_theme"
html_theme_options = {
    "collapse_navigation": False,
    "sticky_navigation": True,
    "navigation_depth": 4,
    "includehidden": True,
    "titles_only": False,
}
# manual.css is maintained directly in the published _static directory.
# Do not ask Sphinx to copy that directory onto itself.
html_static_path = []
html_css_files = list(globals().get("html_css_files", [])) + ["manual.css"]
from pygments.lexers.tcl import TclLexer
from pygments.token import Operator

class MyTclLexer(TclLexer):
    def get_tokens_unprocessed(self, text):
        for i, t, v in super().get_tokens_unprocessed(text):
            if v == "=":
                yield i, Operator, v   # or Name.Builtin
            elif v == "$":
                yield i, Operator, v   # or Name.Builtin
            elif v == "\\":
                yield i, Operator, v   # or Name.Builtin
            elif v == "%":
                yield i, Operator, v   # or Name.Builtin
            elif v == "'":
                yield i, Operator, v   # or Name.Builtin
            else:
                yield i, t, v

def setup(app):
    from sphinx.highlighting import lexers
    lexers["tcl"] = MyTclLexer()
}
# Use one Python environment for Sphinx and the RTD theme; propagate failures.
set python python
if {[info exists ::env(DOC_PYTHON)] && $::env(DOC_PYTHON) ne {}} {
    set python $::env(DOC_PYTHON)
}
if {![file readable [file join $docDir _static manual.css]]} {
    error "missing documentation stylesheet: [file join $docDir _static manual.css]"
}
exec -- $python -m sphinx -E -a -b html [file join $docDir sphinx] $docDir >@stdout 2>@stderr

# ticklechart graphs substitutions
# Embed the chart already written by its example into docs/assets/charts.
# relativePath is relative to docs, including the simulator subdirectory if any.
# Keep the responsive addition idempotent; never copy the chart to another file.
proc chartFrame {relativePath} {
    global docDir
    set filename [file join $docDir $relativePath]
    set html [::fileutil::cat $filename]
    set height 0
    foreach {match pixels} [regexp -all -inline {height:\s*([0-9]+)px} $html] {
        set height [expr {max($height, $pixels)}]
    }
    if {$height == 0} {set height 500}
    # Keep ECharts' coordinate system in sync with the available RTD width.
    set responsive {
<style>
html, body { margin: 0; padding: 0; }
.chart-container { max-width: 100%; }
</style>
<script>
window.addEventListener("load", function () {
    document.querySelectorAll(".chart-container").forEach(function (element) {
        function resize() {
            const chart = window.echarts && echarts.getInstanceByDom(element);
            if (chart) chart.resize();
        }
        resize();
        if (window.ResizeObserver) new ResizeObserver(resize).observe(element);
        else window.addEventListener("resize", resize);
    });
});
</script>
}
    if {[string first $responsive $html] < 0} {
        set html [string map [list </head> "$responsive</head>"] $html]
        ::fileutil::writeFile $filename $html
    }
    set name [file tail $filename]
    set title [string map [list & &amp\; \" &quot\; < &lt\; > &gt\;] [file rootname $name]]
    return "<iframe class=\"doc-chart\" src=\"$relativePath\" title=\"$title\" height=\"$height\" loading=\"lazy\"></iframe>"
}

proc processContentsTutorial {fileContents} {
    global path chartsMap
    dict for {mark file} $chartsMap {
        set fileData [chartFrame [file join $path $file]]
        set fileContents [string map [list "<p>$mark</p>" $fileData $mark $fileData] $fileContents]
    }
    return $fileContents
}

set chartsMap [dict create !ticklechart_mark_diode_iv_ngspice! diode_iv.html !ticklechart_mark_diode_cv_ngspice!\
                       diode_cv.html !ticklechart_mark_switch_oscillator_ngspice! switch_oscillator.html\
                       !ticklechart_mark_four_bit_adder_ngspice! fourbitadder.html !ticklechart_mark_filter_ngspice!\
                       filter.html]
set path assets/charts/ngspice
fileutil::updateInPlace [file join $docDir SpiceGenTcl-Tutorials.html] processContentsTutorial
set chartsMap [dict create !ticklechart_mark_resistor_divider_ngspice! resistor_divider.html]
fileutil::updateInPlace [file join $docDir SpiceGenTcl.html] processContentsTutorial
set chartsMap [dict create !ticklechart_mark_monte_carlo_typ_mag_ngspice! monte_carlo_typ.html\
                       !ticklechart_mark_monte_carlo_dists_ngspice! monte_carlo.html\
                       !ticklechart_mark_monte_carlo_dists_comb_ngspice! monte_carlo_combined.html\
                       !ticklechart_mark_diode_extract_ngspice! diode_extract.html\
                       !ticklechart_mark_inverter_optimization_plot_ngspice! inverter_optimization_plot.html\
                       !ticklechart_mark_inverter_optimization_waveforms_ngspice!\
                       inverter_optimization_waveforms_plot.html]
fileutil::updateInPlace [file join $docDir SpiceGenTcl-Advanced.html] processContentsTutorial
set chartsMap [dict create !ticklechart_mark_c432_test_with_parsing_ngspice! c432_test_with_parsing.html]
fileutil::updateInPlace [file join $docDir SpiceGenTcl-Parser.html] processContentsTutorial

# nroff pages names processing
foreach file [glob -directory $docDir *.n] {
    set old $file
    set tmp [file join $docDir __temp_rename__.n]
    set new [file join $docDir [string tolower [file tail $file]]]
    if {$old eq $new} {continue}
    file rename -force $old $tmp
    file rename -force $tmp $new
}
set specialPages [list spicegentcl-list-of-devices spicegentcl-faq spicegentcl-tutorials spicegentcl-advanced\
                         spicegentcl-tips spicegentcl-parser]
foreach namespacePath $namespacesNroff {
    set tails [list]
    while {$namespacePath ne {}} {
        set tail [string tolower [namespace tail $namespacePath]]
        regsub -all {\s+} [string trim $tail] {-} tail
        set namespacePath [namespace qualifiers $namespacePath]
        lappend tails $tail
    }
    lappend tails [string tolower SpiceGenTcl]
    set manFileName [join [lreverse $tails] -]
    if {$manFileName ni $specialPages} {
        lappend manFilesLinks "${manFileName}(n)"
    }
}

set linksString ".SH SEE ALSO
spicegentcl(n) - package's main page
.br
spicegentcl-list-of-devices(n) - list of availible devices' classes
.br
spicegentcl-faq(n) - answers on common questions
.br
spicegentcl-tutorials(n) - examples of usage with detailed explanations
.br
spicegentcl-advanced(n) - examples of advanced usage
.br
spicegentcl-tips(n) - tips on adding new functionality to the package
.br
spicegentcl-parser(n) - examples of usage netlist parser
.br
.sp 1
Public commands and classes documentation:
.br
[join $manFilesLinks \n.br\n]"

proc addLinks2man {fileContents} {
    global linksString
    append fileContents "\n$linksString"
    return $fileContents
}

foreach file [glob -directory $docDir *.n] {
    fileutil::updateInPlace $file addLinks2man
}
