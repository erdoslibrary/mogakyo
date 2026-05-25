#!/usr/bin/env sh
# Step 3 spec: RecipePanel이 ingredients/steps props를 받는지 검증

Describe 'components/RecipePanel.tsx'
  Describe 'props 인터페이스'
    Example 'ingredients prop을 받아야 한다'
      When run sh -c 'grep -q "ingredients" "${SHELLSPEC_PROJECT_ROOT}/components/RecipePanel.tsx"'
      The status should eq 0
    End

    Example 'steps prop을 받아야 한다'
      When run sh -c 'grep -q "steps" "${SHELLSPEC_PROJECT_ROOT}/components/RecipePanel.tsx"'
      The status should eq 0
    End

    Example '하드코딩된 INGREDIENTS 상수가 없어야 한다'
      When run sh -c '! grep -q "^const INGREDIENTS" "${SHELLSPEC_PROJECT_ROOT}/components/RecipePanel.tsx"'
      The status should eq 0
    End

    Example '하드코딩된 STEPS 상수가 없어야 한다'
      When run sh -c '! grep -q "^const STEPS" "${SHELLSPEC_PROJECT_ROOT}/components/RecipePanel.tsx"'
      The status should eq 0
    End
  End

End
# tsc --noEmit 전체 프로젝트 검사는 step5(page.tsx 배선 완료 후)에서 수행

