#=
CI setup for OM.jl. Run as `julia --project=OM.jl OM.jl/ci/setup.jl`.

The sibling packages (OMFrontend, OMBackend, ...) come from the General registry,
except those checked out inside the OM.jl directory (the layout of the
submodules; see .github/actions/checkout-siblings): OM.jl's own CI checks out
only the siblings of a coordinated change (a branch of the same name), the
integration runs of the sibling packages check out all of them. The paths are
the [sources] of dev/Project.toml, a member of OM.jl's workspace: the entries of
siblings that are not checked out are dropped here, in the CI checkout only.

Nothing is built: OMRuntimeExternalC's library is an artifact, which Pkg
installs with the packages (the parser, OpenModelicaParser, has no native code).
=#
import Pkg, TOML

const ROOT = normpath(joinpath(@__DIR__, ".."))
const DEV_PROJECT = joinpath(ROOT, "dev", "Project.toml")

try
  Pkg.Registry.add("General")
catch err
  occursin("already", sprint(showerror, err)) || rethrow()
end

dev = TOML.parsefile(DEV_PROJECT)
sources = get(dev, "sources", Dict{String, Any}())
checkedOut = filter(sort!(collect(keys(sources)))) do name
  isfile(joinpath(dirname(DEV_PROJECT), sources[name]["path"], "Project.toml"))
end
fromRegistry = setdiff(sort!(collect(keys(sources))), checkedOut)
for name in fromRegistry
  delete!(sources, name)
end
open(io -> TOML.print(io, dev; sorted = true), DEV_PROJECT, "w")
println("Siblings from their checkout: ", isempty(checkedOut) ? "none" : join(checkedOut, ", "))
println("Siblings from General: ", isempty(fromRegistry) ? "none" : join(fromRegistry, ", "))

# test/testUtils.jl loads ADTypes and Sundials, which OM does not depend on.
Pkg.add(["ADTypes", "Sundials"])
Pkg.precompile(; strict = true)
Pkg.status()
