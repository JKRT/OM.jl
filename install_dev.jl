#!/usr/bin/env julia

# Developer install: prepare this checkout with its sibling packages from the
# submodules (the [sources] of dev/Project.toml, a member of the workspace of
# Project.toml). This script expects the submodules to be present:
#   git submodule update --init

import Pkg

const REPO_ROOT = @__DIR__

const REQUIRED_SUBMODULES = [
  "ImmutableList.jl",
  "MetaModelica.jl",
  "OpenModelicaParser.jl",
  "OMFrontend.jl",
  "OMBackend.jl",
  "OMRuntimeExternalC.jl",
]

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

function check_submodules()
  missing = String[]
  for dir in REQUIRED_SUBMODULES
    project_file = joinpath(REPO_ROOT, dir, "Project.toml")
    if !isfile(project_file)
      push!(missing, dir)
    end
  end

  if !isempty(missing)
    error("Missing submodule checkouts: $(join(missing, ", ")). " *
          "Run `git submodule update --init` from $(REPO_ROOT).")
  end
  return nothing
end

function install_dev()
  check_submodules()

  add_registry_if_needed("General", "General")

  @info "Activating OM.jl checkout" project = REPO_ROOT
  Pkg.activate(REPO_ROOT)

  #= Resolve, not only instantiate: instantiate without a manifest does not apply the
     workspace member's [sources] (Julia 1.13.4), so the siblings would come from General. =#
  @info "Resolving the OM.jl workspace (siblings from the submodules)"
  Pkg.resolve()
  Pkg.instantiate()

  @info "Precompiling OM.jl checkout"
  Pkg.precompile()
  return nothing
end

install_dev()
