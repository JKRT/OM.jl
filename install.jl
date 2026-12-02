#!/usr/bin/env julia

# Install OMJL from this checkout: develop it into Julia's default environment;
# `import OM` then works in any Julia session. Its packages (OMFrontend, OMBackend, ...) come from the General
# registry, not from the submodules. Without a checkout, use install.sh (it clones one).
# For working in this checkout's own environment, use install_dev.jl instead.
# Run as `julia install.jl`. Nothing is built: OMRuntimeExternalC's library is
# an artifact, installed by Pkg.

import Pkg

const REPO_ROOT = @__DIR__
#= OMJL's sibling packages: an earlier install tracked them at the submodules <REPO_ROOT>/<name>.jl. =#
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

  #= An install made before the siblings came from General tracks them at the
     submodules of this checkout, which may be gone: a plain develop then fails on
     the missing path. Resolving with only the environment's own packages kept
     (PRESERVE_DIRECT) takes the siblings from General. A missing path counts as
     stale too (an install from another checkout, since moved or deleted).
     Installs from 2021 and before developed the siblings directly: PRESERVE_DIRECT
     keeps those; `] free <name>` takes them from General. =#
  roots = unique([normpath(REPO_ROOT), realpath(REPO_ROOT)])
  stale = [d.name for d in values(Pkg.dependencies())
           if d.is_tracking_path && d.name in SIBLINGS &&
              (!ispath(d.source) || normpath(dirname(d.source)) in roots)]
  @info "Developing OMJL from this checkout" path = REPO_ROOT
  if isempty(stale)
    Pkg.develop(path = REPO_ROOT)
  else
    @info "Siblings at the submodules of an earlier install, now from General" stale
    Pkg.develop(path = REPO_ROOT; preserve = Pkg.PRESERVE_DIRECT)
  end

  @info "Precompiling active environment"
  Pkg.precompile()
  return nothing
end

install()
