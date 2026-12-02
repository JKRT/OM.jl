#!/usr/bin/env julia

# Regular user install from this checkout: OM is not in a registry, so develop
# this checkout into Julia's default environment; `import OM` then works in any
# Julia session. Its packages (OMFrontend, OMBackend, ...) come from the General
# registry, not from the submodules. Without a checkout, use install.sh (it clones one).
# For working in this checkout's own environment, use install_dev.jl instead.
# Run as `julia install.jl`. Nothing is built: OMRuntimeExternalC's library is
# an artifact, installed by Pkg.

import Pkg

const REPO_ROOT = @__DIR__
#= OM.jl's sibling packages: an earlier install tracked them at the submodules <REPO_ROOT>/<name>.jl. =#
const SIBLINGS = ["ImmutableList", "MetaModelica", "OMBackend", "OMFrontend", "OMRuntimeExternalC", "OpenModelicaParser"]
function add_registry_if_needed(spec, name::AbstractString)
  try
    Pkg.Registry.add(spec)
  catch err
    message = sprint(showerror, err)
    if occursin("already installed", message) ||
       occursin("already exists", message) ||
       occursin("has already been added", message)
      @info "Registry already available" name
    else
      rethrow()
    end
  end
end

function install()
  @info "Activating Julia default environment"
  Pkg.activate()

  add_registry_if_needed("General", "General")

  @info "Developing OM from this checkout" path = REPO_ROOT
  Pkg.develop(path = REPO_ROOT)
  #= An install made before the siblings came from General tracks them at the
     submodules of this checkout: resolve again, keeping the versions of the
     environment's own packages only (PRESERVE_DIRECT), to take them from General. =#
  stale = [d.name for d in values(Pkg.dependencies())
           if d.is_tracking_path && d.name in SIBLINGS && isdir(d.source) &&
              dirname(realpath(d.source)) == realpath(REPO_ROOT)]
  if !isempty(stale)
    @info "Siblings at the submodules of an earlier install, now from General" stale
    Pkg.develop(path = REPO_ROOT; preserve = Pkg.PRESERVE_DIRECT)
  end

  @info "Precompiling active environment"
  Pkg.precompile()
  return nothing
end

install()
