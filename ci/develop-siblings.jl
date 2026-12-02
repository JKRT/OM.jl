#=
For CI, not for installing or using OMJL. Develop the sibling packages that ci/setup.jl kept in
dev/Project.toml (the ones checked out) into the active environment, for an environment other than
OMJL's own that adds OM by path: docs/, OMLibraryTesting. Such an environment does not read the
[sources] of OMJL's workspace member dev/Project.toml, so without this it takes every sibling from
General, also a checked-out one of a coordinated change.

Run after ci/setup.jl as `julia --project=<environment> OM.jl/ci/develop-siblings.jl`.
=#
import Pkg, TOML

const DEV_DIR = normpath(joinpath(@__DIR__, "..", "dev"))

sources = get(TOML.parsefile(joinpath(DEV_DIR, "Project.toml")), "sources", Dict{String, Any}())
paths = sort!([normpath(joinpath(DEV_DIR, s["path"])) for s in values(sources)])
println("Siblings developed into ", Base.active_project(), ": ", isempty(paths) ? "none" : join(basename.(paths), ", "))
isempty(paths) || Pkg.develop([Pkg.PackageSpec(path = p) for p in paths])
