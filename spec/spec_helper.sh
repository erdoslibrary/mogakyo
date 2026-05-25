#!/usr/bin/env sh

# Node v24를 PATH 앞에 추가해 pnpm/tsc가 올바른 Node 버전을 사용하도록 보장
NODE_BIN="/goinfre/borlee/.nvm_storage/versions/node/v24.13.1/bin"
NVM_NODE18="/goinfre/borlee/.nvm_storage/versions/node/v18.20.8/bin"
export PATH="${NODE_BIN}:${NVM_NODE18}:${PATH}"

SPECKIT_LIB="${SHELLSPEC_PROJECT_ROOT}/node_modules/speckit/spec/lib/speckit.sh"
if [ -f "${SPECKIT_LIB}" ]; then
  . "${SPECKIT_LIB}"
fi
