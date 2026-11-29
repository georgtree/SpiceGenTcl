

[![Tests](https://github.com/georgtree/SpiceGenTcl/actions/workflows/tests.yml/badge.svg)](https://github.com/georgtree/SpiceGenTcl/actions/workflows/tests.yml)
![drawing](docs/assets/img/spicegentcl_logo.svg)

This package provides Tcl interface to different SPICE and SPICE-like simulator, Ngspice, Xyce.
It was inspired by [PySpice](https://github.com/PySpice-org/PySpice) project, object-oriented interface to
SPICE-like simulators written in Python.

## General concept
The general concept of the package is to build a netlist using Tcl scripts. It is based on the TclOO
object-oriented system, where everything is represented by objects, including elements, models, analyses,
waveforms, and netlists. After defining the netlist, you can run the simulation, read the resulting data, and then
process or display the data using the Tcl scripting language.

This approach differs from the [Tclspice](https://ngspice.sourceforge.io/tclspice.html) extension, which comes
bundled with Ngspice and is tightly bound to the simulator's internal structures. SpiceGenTcl offers a more
flexible approach that can be extended to work with different simulators that use netlists with similar syntax.

## Usage examples
SpiceGenTcl can be used if you need:
- automate some repetitive simulation tasks, and you don't like
  [Nutmeg](https://ngspice.sourceforge.io/ngspice-control-language-tutorial.html) syntax (SPICE standard scripting
  language)
- postprocess output waveforms and data
- change netlist structure on the fly
- simulate different models in the same circuit setup
- run circuit optimization with parameters variations as well as variations in circuit topology
- parse existing netlist and gain control over all circuit elements with Tcl

Currently, there are range of examples for common analyses (DC, AC, transient) for all simulators, and advanced examples
for some of them:
- [Monte-Carlo example](https://georgtree.github.io/SpiceGenTcl/SpiceGenTcl-Advanced.html#monte-carlo-simulation):
  Ngspice, Xyce and LTspice
- [Diode parameters extraction via fitting](https://georgtree.github.io/SpiceGenTcl/SpiceGenTcl-Advanced.html#parameters-extraction-of-diode-model-parameters):
  Ngspice, Xyce and LTspice
- Example of creating custom Verilog-A magnetic core model and simulating transformer with saturation: Ngspice
- [Inverter power optimization](https://georgtree.github.io/SpiceGenTcl/SpiceGenTcl-Advanced.html#inverter-performance-optimization):
  Ngspice

## Supported simulators
- [Ngspice](https://ngspice.sourceforge.io/download.html) - Linux and Windows
- [Xyce](https://xyce.sandia.gov/downloads/executables/) - Linux and Windows
- [LTspice](https://www.analog.com/en/resources/design-tools-and-calculators/ltspice-simulator.html) - Windows and Linux
  (wine)

## Installing
You have two ways: install from git repo (convinient for Linux users) or from archive package release.

### From git repo
Run following commands:
- `git clone https://github.com/georgtree/SpiceGenTcl.git`
- `./configure`
- `sudo make install`

Installation follows the configured prefix: Tcl scripts go to `lib/SpiceGenTcl0.75`, HTML documentation and the license
to `share/SpiceGenTcl0.75/doc`, and manual pages to `share/man/mann` (relative to the prefix, unless their directories
are overridden). `make install DESTDIR=/path/to/stage` stages that layout.  Use both `--prefix=/desired/prefix` and
`--exec-prefix=/desired/prefix` when overriding Tcl's install defaults.  `make uninstall` honors the same directory
overrides and removes package-owned files, preserving unrelated files.

`make doc DOCFLAGS="..."` forwards Ruff options to the generator and reports Sphinx failures as errors.  Documentation
is generated under the source tree's `docs` directory, including in out-of-tree builds.  Ruff, Tcllib, Sphinx, the
package dependencies, and any diagram tools used by the documentation must be available.  Use `TCLLIBPATH` at configure
time or as a make variable to locate dependencies.  `make clean` preserves prebuilt documentation; `make doc-clean`
removes intermediate documentation directories.

For test package in place run `make test`.

For package uninstall run `sudo make uninstall`.

Build-target regression tests can run without simulator dependencies:
```sh
SPICE_BUILD_TEST_TCLCONFIG=/path/to/tcl/lib tclsh9.0 test/buildTargets.test
```
They require make, tar, zip and unzip, and run in an isolated temporary source fixture.

### From archive
`make dist` creates `dist/SpiceGenTcl0.75.tar.gz` using the install targets; `make dist-zip` also creates
`dist/SpiceGenTcl0.75.zip` with the same contents. Override `DIST_ROOT` or `DIST_NAME` as needed.  These are
installation archives, not source bundles: merge their `lib` and `share` directories into the chosen installation
prefix. All configured installation directories must lie under `prefix` for `dist`.  `DESTDIR` does not become part of
the archive. Use the repository for sources, tests and examples.

For a nonstandard prefix, add its library directory to Tcl's search path:
```tcl
lappend auto_path "/chosen/prefix/lib"
```

## Continuous integration and rolling packages

The **Tests** workflow runs on Linux GCC, Windows UCRT64 and Windows MSVC with Tcl 9.1.0.  Each job requires RBC vectors
and exercises ngspice batch/shared, Xyce and LTspice. Linux uses Wine and Xvfb for LTspice. Simulator preflight runs a
voltage divider through each backend with vector output before the four test groups run; missing dependencies fail the
job.

Tcl runtimes and the matching rolling releases of argparse, RBC, tclmeasure, tclsimrawreader and NgspiceTclBridge are
cached. Binary dependency downloads are SHA-256 verified. Linux builds SuiteSparse AMD 7.8.3, serial Trilinos 14.4 and
Xyce 7.10. AMD/Trilinos and Xyce have separate installation caches. Both Windows jobs use the vendor Xyce
binary. ngspice 47 is built as both an executable and a shared library.  LTspice is extracted from its vendor
MSI. Simulator versions/checksums are recorded in `.github/scripts/simulators.json`; a changed vendor download fails
verification until reviewed.  The first Linux build is substantially heavier than a cache hit.

Run **Build packages** manually to test all three configurations and update the [`latest`
release](https://github.com/georgtree/SpiceGenTcl/releases/tag/latest), including checksums.  Archives contain the
existing `lib` and `share` installation layout, without simulators or third-party dependencies. SpiceGenTcl is pure Tcl;
archive toolchain names identify the tested configuration. Failed runs retain available test logs and simulation files
as diagnostic artifacts.

### Native Windows / MSVC

From an x64 Visual Studio developer command prompt, with an MSVC Tcl 9.1 installation:

```bat
set TCLLIBPATH={C:/Tcl91/lib} {C:/path/to/tcllib/modules}
set PATH=C:\Spice64\bin;C:\path\to\Xyce\bin;C:\path\to\LTspice;%PATH%
set NGSPICE_DLL=C:/Spice64_dll/dll-vs
cd win
nmake /f makefile.vc INSTALLDIR=C:\Tcl91
nmake /f makefile.vc INSTALLDIR=C:\Tcl91 test
nmake /f makefile.vc INSTALLDIR=C:\Tcl91 install
```

Install the matching Tcl extension dependencies first. SpiceGenTcl itself requires no C compilation. `TCLDIR` and
`TCLSH` can override the Tcl installation and interpreter; `OUT_DIR`, `LIBDIR`, `DOCDIR`, `MANDIR`, and `DESTDIR`
control build/install locations. Use `TESTFLAGS` for Tcltest arguments.

Targets include `all`, `test`, `install`, `uninstall`, `install-libraries`, `install-doc`, `uninstall-libraries`,
`uninstall-doc`, `doc`, `doc-clean`, `dist`, `dist-zip`, `dist-clean`, `clean`, and `distclean`. `DOCFLAGS` forwards
documentation arguments; `DOC_PYTHON` selects Python for Sphinx. Documentation generation has the same dependencies as
GNU make and writes under `docs`. `clean` preserves prebuilt documentation. `DIST_ROOT` and `DIST_NAME` select the
archive destination/name; native archives use the same prefix-relative layout as GNU make.

## Dependencies
Package is written in pure Tcl with relying on multiple libraries, Tcl version is 9.0. 

- [Tcllib](https://www.tcl.tk/software/tcllib/)
- [argparse](https://github.com/georgtree/argparse) 0.70 or newer
- [ticklecharts](https://github.com/nico-robert/ticklecharts)
- [tclmeasure](https://github.com/georgtree/tclmeasure)
- [tclsimrawreader](https://github.com/georgtree/tclsimrawreader)

For RBC vector data support you need:

- [rbc-tk9](https://github.com/georgtree/rbc-tk9)

For some examples you also need these packages:

- [tclinterp](https://github.com/georgtree/tclinterp)
- [tclopt](https://github.com/georgtree/tclopt)
- [NgspiceTclBridge](https://github.com/georgtree/NgspiceTclBridge)

After simulator installation add path to executable to `PATH` environment variable.

For code coverage test [nagelfar](https://nagelfar.sourceforge.net/) is used, commit 845924 of master branch.

For view test coverage diffs [eskil](http://eskil.tcl.tk/index.html/doc/trunk/htdocs/index.html) is used.

## Documentation and tutorials

Documentation could be found [here](https://georgtree.github.io/SpiceGenTcl/index.html). 

Tutorials describing different examples could be found [here](https://georgtree.github.io/SpiceGenTcl/SpiceGenTcl-Tutorials.html).

Good tutorial for Tcl language could be found [here](http://tcl.tk/man/tcltutorial/html/tcltutorial.html)

Documentation was generated with [ruff!](https://ruff.magicsplat.com/).

## Supported platforms

I personally use Kubuntu 24.04, and I also tested package on Windows 11. 
On Kubuntu I use Tcl/Tk 9.0 compiled from sources, as well as Ngspice and Xyce.
On Windows I use [Magicsplat](https://www.magicsplat.com/tcl-installer/) distribution of Tcl/Tk 9.0. For
Ngspice and Xyce I use precompilled binaries.

<font color="red">**Note**</font>: on Windows by default Ngspice save raw file into ascii format, to pass all tests
(because of different numbers formatting - scientific by default) you need to set binary format by default in .spiceinit
by this line:
```spice
set filetype=binary
```

Tcl is a cross-platform language, and because this package is written in pure Tcl, you can practically run it on any
platform, including Windows, Linux (all flavors), and FreeBSD.  Ngspice is available as pre-compiled binaries for Linux
and Windows, but it can also be compiled on FreeBSD.  Xyce is availible as pre-compiled for Windows, RHEL and MacOS, but
can be compiled to any other platform.

## Quick start

- <font color="red"> **Important note 1**</font>: internally, all device names, parameters, nodes, types, 
reference names, and data vector's names are converted to lowercase after object instantiation. While you can enter
them in any case, they can only be accessed by their lowercase names. This approach aligns with the fact that most
SPICE simulators are case-insensitive. To prevent ambiguity in Tcl code, where the simulator treats mixed-case
names as identical, we convert everything to lowercase. This ensures that we can detect and resolve any duplicate
names in the top-level circuit before generating the netlist.
- <font color="red"> **Important note 2**</font>: this package is not designed to be used with the `.control`
section in Ngspice, the .step statement in LTspice, or multiple DC sweeps, and it does not support reading
parametric sweeps from raw data. The idea of the package is to handle all such tasks within a Tcl script, 
eliminating the need to use the simulator's internal scripting capabilities, and dependence on each simulator
unique ways of handling parametric sweeps, that compromises compatibility. But it is could be done easily in
principle to realize special objects and reading of raw files with parametric sweeps.
- <font color="red"> **Important note 3**</font>: source code follows the pattern, if method or variable name
of the class starts from capital letter, it is intended to be private and not directly accessible from outside the 
object. Even if variable defined as a `property` (you can access it with `configure` method) and start from capital 
letter, it is better to not try to access it directly.

### Packages imports

The first step is import of package:
```tcl
package require SpiceGenTcl
```
Import all commands from ::SpiceGenTcl:
```tcl
namespace import ::SpiceGenTcl::*
```
One of the commands is [::SpiceGenTcl::importNgspice]. By calling this command, we can import all commands related
to the Ngspice simulator, eliminating the need to add the `::SpiceGenTcl::Ngspice` prefix before any command. 
Here's how to do it:
```tcl
importNgspice
```
To plot results of simulation we also import package `ticklecharts`:
```tcl
package require ticklecharts
```

### Circuit definition

Let's try to define simple resistor divider circuit with following netlist:
```
voltage divider netlist
v1 in 0 1
r1 in out 1e3
r2 out 0 2e3
.dc v1 0 5 0.1
```
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/img/resistor_divider_cir_black_github.png">
  <img alt="" src="docs/assets/img/resistor_divider_cir_white.png" width=50% height=50%>
</picture>


First step is creating circuit object:
```tcl
set circuit [Circuit new {voltage divider netlist}]
```

The `Circuit` command creates a new object of the `::SpiceGenTcl::Circuit` class, which is imported from the
`::SpiceGenTcl` namespace and represents the top-level circuit.  The only argument we provide is the name of the
circuit, which will be printed on the first line of the netlist.

The next step is building netlist by addding elements to top circuit object:
```tcl
$circuit add [Vdc new 1 in 0 -dc 1]
$circuit add [R new 1 in out -r 1e3]
$circuit add [R new 2 out 0 -r 2e3]
$circuit add [Dc new -src v1 -start 0 -stop 5 -incr 0.1]
```

An instance of the `::SpiceGenTcl::Circuit` class, referenced by the `circuit` variable, has an
`::SpiceGenTcl::Circuit::add` method that appends the references of argument objects to it. The object-creating commands
`Vdc`, `R`, and `Dc` — which represent a DC voltage source, a basic resistor, and a DC analysis, respectively — are
imported from the `::SpiceGenTcl::Ngspice::Sources`, `::SpiceGenTcl::Ngspice::BasicElements`, and
`::SpiceGenTcl::Ngspice::Analyses` namespaces.

When using the `new` subcommand, you provide the basic arguments for the element. For example, in the `R` command, you
would supply the name '1', the name of the net connected to the positive node 'in', the name of the net connected to the
negative node '0' (which is the global ground), and the resistance value '1e3'.

The last necessary step is to create `::SpiceGenTcl::Simulator` object with command `Batch` from
`::SpiceGenTcl::Ngspice` namespace and attach it to `::SpiceGenTcl::Circuit` object:
```tcl
set simulator [Batch new {batch1} {/usr/local/bin/}]
$circuit configure -Simulator $simulator
```
Now we are ready to run simulation:
```tcl
$circuit runAndRead
```
After the simulation, we can read the resulting data. We use the `::SpiceGenTcl::Circuit::getDataDict` method to
obtain a dictionary where the keys are the names of the result vectors:
```tcl
set data [$circuit getDataDict]
```

The we can get vectors v(in) and v(out) from dictionary `data`:
```tcl
set axis [dict get $data v(in)]
set trace [dict get $data v(out)]
```

### Plotting data

To plot results we use [`ticklecharts`](https://github.com/nico-robert/ticklecharts) package:
```tcl
foreach x $axis y $trace {
    set x [format "%.3f" $x]
    set y [format "%.3f" $y]
    lappend xydata [list $x $y]
}
set chart [ticklecharts::chart new]
$chart Xaxis -name "v(in), V" -minorTick {show "True"} -min 0 -max 5 -type "value" -splitLine {show "True"}
$chart Yaxis -name "v(out), V" -minorTick {show "True"} -min 0 -max 3.5 -type "value" -splitLine {show "True"}
$chart SetOptions -title {} -tooltip {trigger "axis"} -animation "False" -backgroundColor "#212121"
$chart Add "lineSeries" -data $xydata -showAllSymbol "nothing"
set fbasename [file rootname [file tail [info script]]]
set chartDir [file normalize [file join [file dirname [info script]] .. .. .. docs assets charts ngspice]]
file mkdir $chartDir
$chart Render -outfile [file join $chartDir $fbasename.html]
```
To view result, we should open rendered resistor_divider.html chart in browser.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/img/resistor_divider_graph_black_github.png">
  <img alt="" src="docs/assets/img/resistor_divider_graph_white.png" width=100% height=100%>
</picture>
