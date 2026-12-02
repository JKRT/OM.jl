#=
Run the tests of one OMJL sibling package against the other siblings as
checked out next to it (see .github/actions/checkout-siblings), not against
registered releases.

  julia ci/test-package.jl <Package>

For CI (the integration runs of the sibling packages, omjl-ci.yml), not for
installing or using OMJL.

Packages whose Project.toml has [sources] (OMLibraryTesting) are tested from
their own project, where those relative paths resolve, with the siblings
ci/setup.jl kept developed into it (ci/develop-siblings.jl: its [sources] name
OM, OMBackend and OMFrontend only). The others are tested from a temporary
environment that develops every sibling checked out.
`--check-bounds=auto` lets the tests reuse the caches precompiled by setup.jl
(Pkg.test on Julia 1.12 passes --check-bounds=yes, which recompiles everything).

The tests run with threads (JULIA_NUM_THREADS=auto unless set; Pkg.test passes it
to the test process): OMFrontend's parallel instantiation and typing, the default
on the 1.13 line, needs two or more. OMLibraryTesting runs with one: its coverage
workers are separate processes, no parallel workloads there.
=#
import Pkg, TOML

const ROOT = normpath(joinpath(@__DIR__, ".."))
const PKG = ARGS[1]
const DIR = joinpath(ROOT, "$PKG.jl")
const JULIA_ARGS = ["--check-bounds=auto"]
haskey(ENV, "JULIA_NUM_THREADS") || (ENV["JULIA_NUM_THREADS"] = PKG == "OMLibraryTesting" ? "1" : "auto")

if !isfile(joinpath(DIR, "test", "runtests.jl"))
  println("$PKG has no test/runtests.jl")
  exit(0)
end

if haskey(TOML.parsefile(joinpath(DIR, "Project.toml")), "sources")
  Pkg.activate(DIR)
  include(joinpath(@__DIR__, "develop-siblings.jl"))
  Pkg.instantiate()
  Pkg.test(; julia_args = JULIA_ARGS)
else
  Pkg.activate(; temp = true)
  # The siblings checked out (the [sources] of dev/Project.toml that ci/setup.jl kept) and the package under test.
  devDir = joinpath(ROOT, "dev")
  siblings = unique!(push!(String[normpath(joinpath(devDir, src["path"]))
                                  for src in values(get(TOML.parsefile(joinpath(devDir, "Project.toml")), "sources", Dict()))],
                           normpath(joinpath(ROOT, "$PKG.jl"))))
  Pkg.develop([Pkg.PackageSpec(path = d) for d in siblings])
  Pkg.test(PKG; julia_args = JULIA_ARGS)
end
