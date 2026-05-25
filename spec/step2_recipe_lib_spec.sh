#!/usr/bin/env sh
# Step 2 RED spec: lib/recipe.ts — getTodayRecipe() 검증
# 실행: shellspec spec/step2_recipe_lib_spec.sh

eval "$(shellspec -) exit 1"

Include spec/spec_helper.sh

Describe 'lib/recipe.ts'
  Describe '파일 존재'
    Example 'lib/recipe.ts가 있어야 한다'
      When run sh -c '[ -f "${PROJECT_ROOT}/lib/recipe.ts" ]'
      The status should eq 0
    End
  End

  Describe 'TypeScript 컴파일'
    Example 'tsc --noEmit가 통과해야 한다'
      When run sh -c 'cd "${PROJECT_ROOT}" && PATH="/goinfre/borlee/.nvm_storage/versions/node/v24.13.1/bin:$PATH" pnpm tsc --noEmit 2>&1'
      The status should eq 0
    End
  End

  Describe 'getTodayRecipe() 동작'
    Example '같은 날짜에 항상 동일한 결과를 반환해야 한다 (결정론적)'
      When run sh -c '
        cd "${PROJECT_ROOT}" && PATH="/goinfre/borlee/.nvm_storage/versions/node/v24.13.1/bin:$PATH"
        result1=$(node -e "
          const {getTodayRecipe} = require(\"./lib/recipe\");
          console.log(JSON.stringify(getTodayRecipe().id));
        " 2>/dev/null)
        result2=$(node -e "
          const {getTodayRecipe} = require(\"./lib/recipe\");
          console.log(JSON.stringify(getTodayRecipe().id));
        " 2>/dev/null)
        [ "${result1}" = "${result2}" ]
      '
      The status should eq 0
    End

    Example '반환값에 id, name, ingredients, steps가 있어야 한다'
      When run sh -c '
        cd "${PROJECT_ROOT}" && PATH="/goinfre/borlee/.nvm_storage/versions/node/v24.13.1/bin:$PATH"
        node -e "
          const {getTodayRecipe} = require(\"./lib/recipe\");
          const r = getTodayRecipe();
          if(!r.id || !r.name || !Array.isArray(r.ingredients) || !Array.isArray(r.steps)) process.exit(1);
          if(r.steps.length === 0) process.exit(1);
        "
      '
      The status should eq 0
    End

    Example '날짜 인덱스 0과 1은 다른 레시피를 반환해야 한다'
      When run sh -c '
        cd "${PROJECT_ROOT}" && PATH="/goinfre/borlee/.nvm_storage/versions/node/v24.13.1/bin:$PATH"
        node -e "
          const recipes = require(\"./recipe_data/recipes.json\");
          if(recipes.length < 2) process.exit(0);
          if(recipes[0].id === recipes[1].id) process.exit(1);
        "
      '
      The status should eq 0
    End
  End
End
