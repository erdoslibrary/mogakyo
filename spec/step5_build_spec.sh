#!/usr/bin/env sh
# Step 5 RED spec: 최종 빌드 및 금지 파일 미수정 검증
# 실행: shellspec spec/step5_build_spec.sh

eval "$(shellspec -) exit 1"

Include spec/spec_helper.sh

FORBIDDEN_FILES="components/ChatRoom.tsx components/UserBoard.tsx components/LivePanel.tsx hooks/useChatMessages.ts hooks/useUserSession.ts"

Describe '금지 파일 미수정 검증'
  Example 'feat/recipe 브랜치에서 금지 파일이 수정되지 않았어야 한다'
    When run sh -c '
      cd "${PROJECT_ROOT}"
      changed=$(git diff main...HEAD --name-only 2>/dev/null)
      for f in '"${FORBIDDEN_FILES}"'; do
        if echo "${changed}" | grep -q "^${f}$"; then
          echo "FORBIDDEN: ${f} was modified" >&2
          exit 1
        fi
      done
    '
    The status should eq 0
  End
End

Describe 'pnpm lint'
  Example 'ESLint가 통과해야 한다'
    When run sh -c 'cd "${PROJECT_ROOT}" && PATH="/goinfre/borlee/.nvm_storage/versions/node/v24.13.1/bin:$PATH" pnpm lint 2>&1'
    The status should eq 0
  End
End

Describe 'pnpm build'
  Example '프로덕션 빌드가 성공해야 한다'
    When run sh -c 'cd "${PROJECT_ROOT}" && PATH="/goinfre/borlee/.nvm_storage/versions/node/v24.13.1/bin:$PATH" pnpm build 2>&1'
    The status should eq 0
  End
End
