#!/usr/bin/env sh

SPECKIT_LIB="${SHELLSPEC_PROJECT_ROOT}/node_modules/speckit/spec/lib/speckit.sh"
if [ -f "${SPECKIT_LIB}" ]; then
  . "${SPECKIT_LIB}"
fi
