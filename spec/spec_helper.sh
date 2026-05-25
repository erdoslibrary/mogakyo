#!/usr/bin/env sh

# ShellSpec helper for gdg_hack recipe feature specs

SHELLSPEC_HELPERDIR="$(dirname "$0")"
export SHELLSPEC_HELPERDIR

# Include speckit library if available
SPECKIT_LIB="${PWD}/node_modules/speckit/spec/lib/speckit.sh"
if [ -f "${SPECKIT_LIB}" ]; then
  . "${SPECKIT_LIB}"
fi

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export PROJECT_ROOT
