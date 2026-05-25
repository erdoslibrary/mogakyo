#!/usr/bin/env sh
# Step 2 spec: lib/recipe.ts — getTodayRecipe() 검증

Describe 'lib/recipe.ts'
  Describe '파일 존재'
    Example 'lib/recipe.ts가 있어야 한다'
      When run sh -c '[ -f "${SHELLSPEC_PROJECT_ROOT}/lib/recipe.ts" ]'
      The status should eq 0
    End
  End

  Describe '소스 구조'
    Example 'getTodayRecipe 함수가 export되어야 한다'
      When run sh -c 'grep -q "export function getTodayRecipe" "${SHELLSPEC_PROJECT_ROOT}/lib/recipe.ts"'
      The status should eq 0
    End

    Example 'getDayOfYear 또는 날짜 기반 인덱스 로직이 있어야 한다'
      When run sh -c 'grep -q "dayOfYear\|getDate\|getTime\|getFullYear" "${SHELLSPEC_PROJECT_ROOT}/lib/recipe.ts"'
      The status should eq 0
    End

    Example 'recipes.json을 import해야 한다'
      When run sh -c 'grep -q "recipes.json" "${SHELLSPEC_PROJECT_ROOT}/lib/recipe.ts"'
      The status should eq 0
    End
  End

  Describe 'TypeScript 컴파일'
    Example 'tsc --noEmit가 통과해야 한다'
      When run sh -c 'cd "${SHELLSPEC_PROJECT_ROOT}" && ./node_modules/.bin/tsc --noEmit 2>&1'
      The status should eq 0
    End
  End
End
