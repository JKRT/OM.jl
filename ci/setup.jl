#=
CI setup for OMJL. Run as `julia --project=OM.jl OM.jl/ci/setup.jl`. For CI (the
workflows of OMJL and its sibling packages), not for installing or using OMJL:
that is install.sh / install.jl, and install_dev.jl for work in a checkout.

The sibling packages (OMFrontend, OMBackend, ...) come from the General registry,
except those checked out inside the OMJL checkout (the layout of the
submodules; see .github/actions/checkout-siblings): OMJL's own CI checks out
only the siblings of a coordinated change (a branch of the same name), the
integration runs of the sibling packages check out all of them. The paths are
the [sources] of dev/Project.toml, a member of OMJL's workspace: in CI (the
CI environment variable "true") the entries of siblings that are not checked
out are dropped here. Outside CI the file is left as it is: a checkout for work
has every submodule (install_dev.jl).

General is the only registry: in CI a cached depot's OpenModelica registry is
removed, as it may hold a version General does not have yet.

Another environment than OMJL's (docs/, OMLibraryTesting) takes the siblings
kept here with ci/develop-siblings.jl.

Nothing is built: OMRuntimeExternalC's library is an artifact, which Pkg
installs with the packages (the parser, OpenModelicaParser, has no native code).
=#
import Pkg, TOML

const ROOT = normpath(joinpath(@__DIR__, ".."))
const DEV_PROJECT = joinpath(ROOT, "dev", "Project.toml")
const IN_CI = get(ENV, "CI", "") == "true"

if IN_CI && isdir(joinpath(first(DEPOT_PATH), "registries", "OpenModelica"))
  println("Removing the OpenModelica registry of the cached depot")
  Pkg.Registry.rm("OpenModelica")
end
isfile(joinpath(first(DEPOT_PATH), "registries", "General.toml")) ||
  isdir(joinpath(first(DEPOT_PATH), "registries", "General")) || Pkg.Registry.add("General")
Pkg.Registry.status()

dev = TOML.parsefile(DEV_PROJECT)
sources = get(dev, "sources", Dict{String, Any}())
checkedOut = filter(sort!(collect(keys(sources)))) do name
  isfile(joinpath(dirname(DEV_PROJECT), sources[name]["path"], "Project.toml"))
end
fromRegistry = setdiff(sort!(collect(keys(sources))), checkedOut)
if !isempty(fromRegistry)
  IN_CI || error("Siblings not checked out: ", join(fromRegistry, ", "),
                 ". Outside CI, run `git submodule update --init` and install_dev.jl.")
  for name in fromRegistry
    delete!(sources, name)
  end
  open(io -> TOML.print(io, dev; sorted = true), DEV_PROJECT, "w")
end
println("Siblings from their checkout: ", isempty(checkedOut) ? "none" : join(checkedOut, ", "))
println("Siblings from General: ", isempty(fromRegistry) ? "none" : join(fromRegistry, ", "))

# test/testUtils.jl loads ADTypes and Sundials, which OM does not depend on.
Pkg.add(["ADTypes", "Sundials"])
Pkg.precompile(; strict = true)
Pkg.status()
