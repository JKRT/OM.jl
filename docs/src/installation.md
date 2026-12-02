# Installation

OMJL is a multi-package project: the compiler stages are separate packages
(`OMFrontend`, `OMBackend`, `OpenModelicaParser`, …) in the General registry.

## Requirements

- **Julia 1.13** (the project's `[compat]` pins `julia = "1.13"`).
- Git.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/JKRT/OM.jl/master/install.sh | sh
```

`install.sh` clones OMJL into `~/.julia/dev/OM` and develops it into Julia's default
environment; from a checkout, `julia install.jl` does the same. Nothing is built: the
C library of OMRuntimeExternalC is an artifact, installed by Pkg.

The compiler packages are also usable on their own: `] add OMFrontend OMBackend`.

!!! note "The OpenModelica registry"
    The [OpenModelica registry](https://github.com/OpenModelica/OpenModelicaRegistry)
    holds OMJL's packages too, and the packages of the earlier compiler (Absyn,
    SCode, DAE, ListUtil, ArrayUtil, OMParser). OMJL does not need it. It can hold
    a version General does not have yet, which Pkg then installs;
    `] registry rm OpenModelica` removes it.

## Work in the checkout

For work on OMJL and its packages; to use OMJL, the installation above is enough.

The repository carries the packages as git submodules. `dev/Project.toml`, a member
of the workspace of `Project.toml`, points `julia --project=.` at them:

```bash
git clone https://github.com/JKRT/OM.jl.git
cd OM.jl
git submodule update --init
julia install_dev.jl
```

`install_dev.jl` runs `Pkg.resolve()`: `Pkg.instantiate()` alone, without a manifest,
takes the packages from General instead of the submodules.

## First run

```julia
using OM
sol = OM.simulate("Modelica.Mechanics.MultiBody.Examples.Elementary.Pendulum";
                  MSL_Version = "MSL:3.2.3", stopTime = 1.0)
```

The first call compiles a large dependency tree (ModelingToolkit,
DifferentialEquations); subsequent runs in the same session are fast.

## Keep a warm Julia session

For both regular use and development, start Julia in the project environment
(`julia --project=.` from this repository) and keep that REPL running. Repeated
translation and simulation calls then reuse compiled compiler and SciML code.

During development, install Revise in your default Julia environment and load
it before OM:

```julia
using Revise
using OM
```

Revise applies most source edits without a restart. Run `Revise.revise()` when
needed, and call `OM.clearCaches!()` after changes that can invalidate generated
models or backend caches.

## Other MSL versions and third-party libraries

`MSL_Version` selects the bundled MSL (3.2.3 or 4.1.0). Other versions and other
libraries are installed ones (OMJL's `~/OMJL/libraries`, where `installLibrary` puts a
library cloned from its git repository, or OpenModelica's `~/.openmodelica/libraries`),
loaded and passed by their key:

```julia
OM.installLibrary("ExternData"; version = "3.2.0", url = "https://github.com/modelica-3rdparty/ExternData")
key = OM.loadInstalledLibrary("ExternData")
(fm, _) = OM.flatten("ExternData.Examples.CSVTest"; libraries = [key])
```

Where libraries come from, how to install one, and what happens when one is
missing: [Libraries](libraries.md).
