#!/usr/bin/env sh
# Install OMJL into Julia's default environment.
#
# Clones OMJL and develops the checkout; `import OM` then works in any Julia
# session. Its packages (OMFrontend, OMBackend, ...) come
# from the General registry; the submodules are for work in the checkout.
#
#   OM_JL_DIR  where the checkout goes (default ~/.julia/dev/OM); an existing
#              checkout there is updated
#   OM_JL_URL  repository to clone (default https://github.com/JKRT/OM.jl.git)
#   OM_JL_REF  branch, tag or commit to check out (default: the default branch)

set -eu

for tool in julia git; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "install.sh: $tool is required but was not found on PATH." >&2
    exit 1
  fi
done

OM_JL_DIR=${OM_JL_DIR:-"$HOME/.julia/dev/OM"}
OM_JL_URL=${OM_JL_URL:-https://github.com/JKRT/OM.jl.git}

if [ -d "$OM_JL_DIR/.git" ] || [ -f "$OM_JL_DIR/.git" ]; then
  echo "Updating the OMJL checkout in $OM_JL_DIR..."
  git -C "$OM_JL_DIR" fetch --quiet origin
  if [ -n "${OM_JL_REF:-}" ]; then
    git -C "$OM_JL_DIR" checkout --quiet "$OM_JL_REF"
  else
    git -C "$OM_JL_DIR" pull --quiet --ff-only
  fi
else
  echo "Cloning OMJL into $OM_JL_DIR..."
  mkdir -p "$(dirname "$OM_JL_DIR")"
  git clone --quiet "$OM_JL_URL" "$OM_JL_DIR"
  if [ -n "${OM_JL_REF:-}" ]; then
    git -C "$OM_JL_DIR" fetch --quiet origin "$OM_JL_REF"
    git -C "$OM_JL_DIR" checkout --quiet FETCH_HEAD
  fi
fi

echo "Installing OMJL into Julia's default environment..."

# Nothing is built: OMRuntimeExternalC's library is an artifact, installed by Pkg.
OM_JL_DIR="$OM_JL_DIR" julia --startup-file=no -e '
import Pkg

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

Pkg.activate()
add_registry_if_needed("General", "General")

# An install made before the siblings came from General tracks them at the
# submodules of the checkout (<OM_JL_DIR>/<name>.jl), which may be gone: a plain
# develop then fails on the missing path. Resolving with only the packages the
# environment adds itself kept (PRESERVE_DIRECT) takes the siblings from General.
# A missing path counts as stale too (an install from another checkout, since
# moved or deleted). Installs from 2021 and before developed the siblings
# directly: PRESERVE_DIRECT keeps those; `] free <name>` takes them from General.
const SIBLINGS = ["ImmutableList", "MetaModelica", "OMBackend", "OMFrontend", "OMRuntimeExternalC", "OpenModelicaParser"]
roots = unique([normpath(ENV["OM_JL_DIR"]), realpath(ENV["OM_JL_DIR"])])
stale = [d.name for d in values(Pkg.dependencies())
         if d.is_tracking_path && d.name in SIBLINGS &&
            (!ispath(d.source) || normpath(dirname(d.source)) in roots)]
if isempty(stale)
  Pkg.develop(path = ENV["OM_JL_DIR"])
else
  @info "Siblings at the submodules of an earlier install, now from General" stale
  Pkg.develop(path = ENV["OM_JL_DIR"]; preserve = Pkg.PRESERVE_DIRECT)
end
Pkg.precompile()
'

echo "OMJL installation complete (checkout: $OM_JL_DIR)."
