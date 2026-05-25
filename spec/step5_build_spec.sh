#!/usr/bin/env sh
# Step 5 spec: 최종 빌드 및 금지 파일 미수정 검증

FORBIDDEN_FILES="components/ChatRoom.tsx components/UserBoard.tsx components/LivePanel.tsx hooks/useChatMessages.ts hooks/useUserSession.ts"

Describe '금지 파일 미수정 검증'
  Example 'feat/recipe 브랜치에서 금지 파일이 수정되지 않았어야 한다'
    When run sh -c '
      cd "${SHELLSPEC_PROJECT_ROOT}"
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

Describe 'TypeScript 컴파일'
  Example 'tsc --noEmit가 통과해야 한다'
    When run sh -c 'cd "${SHELLSPEC_PROJECT_ROOT}" && node /goinfre/borlee/gdg_hack/node_modules/.pnpm/typescript@5.9.3/node_modules/typescript/bin/tsc --noEmit 2>&1'
    The status should eq 0
  End
End

Describe 'getTodayRecipe 배선 확인'
  Example 'page.tsx에서 getTodayRecipe를 import해야 한다'
    When run sh -c 'grep -q "getTodayRecipe" "${SHELLSPEC_PROJECT_ROOT}/app/page.tsx"'
    The status should eq 0
  End

  Example 'page.tsx가 HeroSection에 recipeName을 전달해야 한다'
    When run sh -c 'grep -q "recipeName={" "${SHELLSPEC_PROJECT_ROOT}/app/page.tsx"'
    The status should eq 0
  End

  Example 'page.tsx가 RecipePanel에 ingredients와 steps를 전달해야 한다'
    When run sh -c 'grep -q "ingredients={" "${SHELLSPEC_PROJECT_ROOT}/app/page.tsx" && grep -q "steps={" "${SHELLSPEC_PROJECT_ROOT}/app/page.tsx"'
    The status should eq 0
  End
End
