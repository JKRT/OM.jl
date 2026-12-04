# OpenModelicaJL (OMJL) [![CI](https://github.com/JKRT/OM.jl/actions/workflows/CI.yml/badge.svg?branch=master)](https://github.com/JKRT/OM.jl/actions/workflows/CI.yml) [![Coverage](https://img.shields.io/endpoint?url=https://jkrt.github.io/OM.jl/coverage.json)](https://github.com/JKRT/OM.jl/actions/workflows/CI.yml?query=branch%3Amaster) [![MSL 4.1.0 coverage](https://img.shields.io/endpoint?url=https%3A%2F%2Fopenmodelica.github.io%2FOMLibraryTesting.jl%2Fmsl-4.1.0%2Fbadge.json)](https://openmodelica.github.io/OMLibraryTesting.jl/msl-4.1.0/) [![Docs](https://img.shields.io/badge/docs-dev-blue.svg)](https://jkrt.github.io/OM.jl/dev/) [![License: OSMC-PL](https://img.shields.io/badge/license-OSMC--PL-lightgrey.svg)](OSMC-License.txt)
A Modelica Environment in Julia.

OMJL is a Modelica compiler written in Julia. It allows users to mix Modelica and Julia for modeling and simulation, so it is a Modelica environment with access to all tooling for symbolic-numeric computing in Julia. 

## Coverage
It supports Modelica library handling and much much more. 
<img width="834" height="434" alt="image" src="https://github.com/user-attachments/assets/70309580-9d1e-4ccf-85c4-edc174d0eb7a" />

The coverage of the MSL standard library for OMJL can be found [here](https://openmodelica.github.io/OMLibraryTesting.jl/msl-4.1.0/).

Documentation: <https://jkrt.github.io/OM.jl/dev/> (installation, examples, [Modelica libraries](https://jkrt.github.io/OM.jl/dev/libraries/), large array models, [scripting in Julia](https://jkrt.github.io/OM.jl/dev/julia/) and with `.mos`, [coverage](https://jkrt.github.io/OM.jl/dev/coverage/), [troubleshooting](https://jkrt.github.io/OM.jl/dev/troubleshooting/), API).

In the REPL, `OM.help()` lists the main functions by task and `OM.help(:examples)` shows worked examples:
models of the MSL, of libraries of your own and of installed ones (their files are in
[`examples/Libraries`](examples/Libraries)).

Please leave a star or make an issue to support the repository!

## Installation

Julia 1.13 and git. OMJL's packages (OMFrontend, OMBackend, OpenModelicaParser, MetaModelica, ImmutableList,
OMRuntimeExternalC) and all their dependencies are in Julia's General registry, the one a fresh Julia has.
To install OMJL:

```bash
curl -fsSL https://raw.githubusercontent.com/JKRT/OM.jl/master/install.sh | sh
```

This clones OMJL into `~/.julia/dev/OM` and develops it into Julia's default environment, so `import OM`
works in any session; from a checkout, `julia install.jl` does the same. The compiler packages alone:
`] add OMFrontend OMBackend`. Details: [installation guide](https://jkrt.github.io/OM.jl/dev/installation/).

The [OpenModelica registry](https://github.com/OpenModelica/OpenModelicaRegistry) holds these packages too, and
the packages of the earlier compiler (Absyn, SCode, DAE, ListUtil, ArrayUtil, OMParser). OMJL does not need it.
It can hold a version General does not have yet, which Pkg then installs; `] registry rm OpenModelica` removes it.

## Showcase: animating MultiBody models

The Manutec r3 robot (`Modelica.Mechanics.MultiBody.Examples.Systems.RobotR3.fullRobot`)
simulated end-to-end with OMJL and animated from the resulting joint angles:

<img src="examples/Animation/Robot/robot.gif" width="360" alt="Manutec r3 animation">

This is a full electro-mechanical model: six motor drives with gear friction and
PI controllers, a path planner, and the multibody mechanics. See
[`examples/Animation/Robot`](examples/Animation/Robot) for the runnable example and
the forward-kinematics walkthrough.

The one-cylinder engine (`Modelica.Mechanics.MultiBody.Examples.Loops.Engine1a`),
a planar slider-crank loop solved by OMJL and animated from the crankshaft angle:

<img src="examples/Animation/Engine/engine.gif" width="260" alt="Engine1a slider-crank animation">

See [`examples/Animation/Engine`](examples/Animation/Engine) for the runnable
example and the slider-crank walkthrough.

## Modelica libraries

OMJL ships the Modelica Standard Library 3.2.3 and 4.1.0, and loads any other Modelica library: installed with
OpenModelica, installed by OMJL from its git repository (GitHub, say), or a folder of your own. The libraries a
library uses come along, and a missing one is reported by name before anything is parsed.

**→ [Libraries guide, with examples](https://jkrt.github.io/OM.jl/dev/libraries/)**

```julia
import OM

# The bundled MSL, by version
OM.simulate("Modelica.Blocks.Examples.PID_Controller"; MSL_Version = "MSL:4.1.0", stopTime = 4.0)

# A library from GitHub, installed once into ~/OMJL/libraries (Windows: %APPDATA%\OMJL\libraries)
OM.installLibrary("ExternData"; version = "3.2.0", url = "https://github.com/modelica-3rdparty/ExternData")
key = OM.loadInstalledLibrary("ExternData")

# A model of an installed library (Buildings is registered: no url needed). A loaded library stays
# loaded, as in omc: later calls see it without `libraries` (OM.loadedLibraries(), OM.unloadLibrary)
OM.installLibrary("Buildings"; version = "13.0.0")
key = OM.loadInstalledLibrary("Buildings")
sol = OM.simulate("Buildings.Controls.OBC.CDL.Reals.Validation.Add")

# Your own model on an installed library (Smoothing.mo uses Modelica.Blocks; the guide shows it)
msl = OM.loadInstalledLibrary("Modelica"; version = "4.1.0")
sol = OM.simulate("Smoothing", "Smoothing.mo")

# What is installed: OMJL's directory and OpenModelica's
OM.libraries()
```

## Developer instructions
---

For work on OMJL and its packages; to use OMJL, the installation above is enough.

The packages OMJL uses (OMFrontend, OMBackend, OpenModelicaParser, MetaModelica,
ImmutableList, OMRuntimeExternalC) are in the General registry. To work on them, check
out the submodules and resolve the checkout's workspace: `dev/Project.toml` points
`julia --project=.` at the submodules.

```
git submodule update --init
julia install_dev.jl
```

`install_dev.jl` runs `Pkg.resolve()`: `Pkg.instantiate()` alone, without a manifest,
takes the packages from General. The submodules follow master with
`git submodule update --remote`.

## Example usage
Navigate to the test directory.
```
cd test
```

```julia
using Plots
import OM
OM.translate("HelloWorld", "./Models/HelloWorld.mo");
res = OM.simulate("HelloWorld");
# Optional debugging aid:
# OM.translate("HelloWorld", "./Models/HelloWorld.mo"; warnMissingStartValues = true)
# OM.simulate("HelloWorld"; warnMissingStartValues = true)
plot(res)
#= Resimulate the same model, from 0.0 to 2.0 =#
sol = OM.resimulate("HelloWorld"; startTime = 0.0, stopTime = 2.0)
plot(sol)
```

Simulating & Plotting a simple mechanical system.
```modelica
model SimpleMechanicalSystem
  parameter Real J1 = 1 , J2 = 1;
  constant Real C = 1;
  Real u;
  Real Phi_1, Phi_2;
  Real omega_1 , omega_2;
  Real tau_1, tau_2, tau_3;
initial equation
  omega_1 = 0;
  omega_2 = 0;
  Phi_1 = 0;
  Phi_2 = 0;
equation
  u = time;
  // The Algebraic variables
  tau_1 = u;
  tau_2 = C * (Phi_2 - Phi_1);
  tau_3 = -tau_2;
  der(Phi_1) = omega_1 ;
  der(Phi_2) = omega_2;
  der(omega_1) = (tau_1 + tau_2) / J1;
  der(omega_2) = tau_3 / J2;
end SimpleMechanicalSystem;
```
Execute the following commands:
```julia
using Plots
import OM
OM.translate("SimpleMechanicalSystem", "./Models/SimpleMechanicalSystem.mo");
sol = OM.simulate("SimpleMechanicalSystem");
plot(sol)
#= Resimulate the system from 0.0 to 3.0 =#
sol = OM.resimulate("SimpleMechanicalSystem"; startTime = 0.0, stopTime = 3.0)
plot(sol)
```

### Exporting Flat Modelica
Navigate to the test folder.

In the test folder we have the following Influenza model:

```modelica
model Influenza
  input Real Introduction = 77;
  Population Immune_Popul(p(start = 10));
  Population Non_Infected_Popul(p(start = 100));
  Population Infected_Popul(p(start = 50));
  Population Sick_Popul(p(start = 0));
  Division Incubation;
  Division Cure_Rate;
  Division Activation;
  Division Perc_Infected;
  Constants Time_to_Breakdown;
  Constants Sickness_Duration;
  Constants Contraction_Rate;
  Constants Immune_Period;
  Sum Contagious_Popul;
  Sum Non_Contagious_Popul;
  Sum Total_Popul;
  Sum Temp3;
  Product1 Contacts_Wk;
  Product2 Temp1;
  Product2 Temp2;
  Minimum Infection_Rate;
equation
  connect(Incubation.in_1,Infected_Popul.out_1);
  connect(Incubation.in_2,Time_to_Breakdown.out_1);
  connect(Infected_Popul.in_2,Incubation.out_1);
  connect(Sick_Popul.in_1,Incubation.out_1);
  connect(Cure_Rate.in_1,Sick_Popul.out_1);
  connect(Cure_Rate.in_2,Sickness_Duration.out_1);
  connect(Immune_Popul.in_1,Cure_Rate.out_1);
  connect(Sick_Popul.in_2,Cure_Rate.out_1);
  connect(Activation.in_1,Immune_Popul.out_1);
  connect(Activation.in_2,Immune_Period.out_1);
  connect(Immune_Popul.in_1,Activation.out_1);
  connect(Non_Infected_Popul.in_1,Activation.out_1);
  connect(Temp2.in_1,Contraction_Rate.out_1);
  connect(Contagious_Popul.in_1,Infected_Popul.out_1);
  connect(Contagious_Popul.in_2,Sick_Popul.out_1);
  connect(Perc_Infected.in_1,Contagious_Popul.out_1);
  connect(Total_Popul.in_1,Contagious_Popul.out_1);
  connect(Non_Contagious_Popul.in_1,Non_Infected_Popul.out_1);
  connect(Non_Contagious_Popul.in_2,Immune_Popul.out_1);
  connect(Total_Popul.in_2,Non_Contagious_Popul.out_1);
  connect(Perc_Infected.in_2,Total_Popul.out_1);
  connect(Temp1.in_1,Perc_Infected.out_1);
  connect(Contacts_Wk.in_1,Non_Infected_Popul.out_1);
  connect(Temp1.in_2,Contacts_Wk.out_1);
  connect(Temp2.in_2,Temp1.out_1);
  connect(Temp3.in_1,Temp2.out_1);
  Temp3.in_2 = Introduction;
  connect(Infection_Rate.in_1,Temp3.out_1);
  connect(Infection_Rate.in_2,Non_Infected_Popul.out_1);
  connect(Infected_Popul.in_1,Infection_Rate.out_1);
  connect(Non_Infected_Popul.in_2,Infection_Rate.out_1);
end Influenza;
```

To export this model to flat Modelica. Execute the following command:

```julia
flatModelica = OM.exportModelica("Influenza", "./Models/Influenza.mo")
print(modelName)
```
### Using different versions of the Modelica Standard Library
MSL 4.1.0 (the default) and 3.2.3 are bundled; `MSL_Version` picks one for a model in a file:

```julia
jl = OM.translate("<model_using_msl_4>", "<filepath>"; MSL = true, MSL_Version = "MSL:4.1.0")
jl = OM.translate("<model_using_msl_3>", "<filepath>"; MSL = true, MSL_Version = "MSL:3.2.3")
```

Any other version, and any other library, is an installed one: see [Modelica libraries](#modelica-libraries) and
the [Libraries guide](https://jkrt.github.io/OM.jl/dev/libraries/).

### Additional notes
There are some code examples in the test folder at the root of the repository `OM/test/runtests.jl`
To run the test and get more ideas on how to use this package you can run the test and see how the code is defined there.

```julia
include("runtests.jl")
```

## How do I export my simulation result to OpenModelica?
To export your simulation result you can use the exportCSV function.
For more information about the function type `julia>? OM.exportCSV` in your terminal.

Example:
```julia
julia> OM.translate("HelloWorld", "./Models/HelloWorld.mo");
julia> sol = OM.simulate("HelloWorld");
julia> OM.exportCSV("HelloWorld", sol)
"HelloWorld_res.csv"
```
You can then open `HelloWorld_res.csv` using OMEdit and view the simulation results.

Furthermore, you can of course you can use the Plots.jl package to plot as well. CSV.jl and DataFrames.jl
are not dependencies of OM (`exportCSV` writes the file itself): add them to your environment to read
the file back (`] add CSV DataFrames`).

```julia
julia> begin
import OM
import CSV
import DataFrames
using Plots
sol = OM.simulate("HelloWorld", "./Models/HelloWorld.mo")
OM.exportCSV("modelName", sol; filePath = "filename.csv")
f = CSV.read("./filename.csv", DataFrames.DataFrame)
DataFrames.DataFrame(f)
plot(f.time, f.x)
end
```

## Other useful commands
```julia
#Lists compiled models
OM.OMBackend.availableModels()
#Prints a compiled model
OM.OMBackend.exportModel(stdout, <model name>)
#Write a model to file as Julia source
OM.OMBackend.exportModel("model.jl", <model name>)
# Plotting a specific variable from an obtained solution if you are using Plots.jl
using Plots
plot(sol[:t], sol[:x])
```

## Troubleshooting

### Debug logging

Backend and VSS (Variable Structure Systems) debug logging can be enabled via environment variables.
These are checked at module load time, so they must be set before starting Julia:

```bash
# Enable backend logging
ENABLE_BACKEND_LOGGING=true julia

# Enable VSS runtime debug logging
ENABLE_VSS_DEBUG=true julia

# Enable both
ENABLE_BACKEND_LOGGING=true ENABLE_VSS_DEBUG=true julia
```

## Submodules

OMJL is composed of several submodules, each in its own directory:

| Submodule | Description |
|-----------|-------------|
| **OpenModelicaParser.jl** | Modelica parser (`OpenModelicaParser.Parser`) and the abstract syntax tree it produces (`OpenModelicaParser.Absyn`); formerly OMParser.jl and the package Absyn.jl |
| **OMFrontend.jl** | The new frontend (NF) that performs instantiation, typing, flattening, and simplification; holds the SCode (`OMFrontend.SCode`) data structures, and the list and array utilities `OMFrontend.ListUtil` and `OMFrontend.ArrayUtil`; formerly the packages SCode.jl, ListUtil.jl and ArrayUtil.jl |
| **OMBackend.jl** | Backend that lowers the flat model to its own IR (OMJLIR), runs its passes, matches and sorts it into the simulation code, and generates and simulates the system via ModelingToolkit.jl |
| **MetaModelica.jl** | Julia implementation of MetaModelica language constructs (uniontypes, pattern matching, immutable lists) |
| **ImmutableList.jl** | Immutable cons-list implementation used throughout the compiler |
| **OMRuntimeExternalC.jl** | Runtime bindings to external C libraries (ModelicaIO, ModelicaStandardTables, ModelicaExternalC) used by compiled models |
| **OMLibraryTesting.jl** | Test harness for running MSL coverage and regression tests |

All submodules are fetched via `git submodule update --init --recursive`.

## Citing OMJL
If you use OMJL, please cite the journal paper and the thesis (BibTeX in [CITATION.bib](CITATION.bib)):

- Tinnerholm, J., Pop, A., & Sjölund, M. (2022). A Modular, Extensible, and Modelica-Standard-Compliant OpenModelica
  Compiler Framework in Julia Supporting Structural Variability. *Electronics*, 11(11), 1772.
  [doi:10.3390/electronics11111772](https://doi.org/10.3390/electronics11111772)
- Tinnerholm, J. (2025). *Dynamic and Variable-Structure System Modeling for Equation-Based Languages: Applications,
  Methods and Tools*. PhD thesis, Linköping University. Linköping Studies in Science and Technology, Dissertations
  No. 2491. [doi:10.3384/9789181183375](https://doi.org/10.3384/9789181183375)

## Collaboration & Contact
Please email me at the email located here [LiU-page](https://liu.se/en/employee/johti17)
