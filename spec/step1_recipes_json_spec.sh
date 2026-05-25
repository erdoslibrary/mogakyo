#!/usr/bin/env sh
# Step 1 spec: recipe_data/recipes.json 구조 검증

Describe 'recipe_data/recipes.json'
  Describe '파일 존재'
    Example '파일이 있어야 한다'
      When run sh -c '[ -f "${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json" ]'
      The status should eq 0
    End
  End

  Describe 'JSON 구조'
    Example '배열이어야 한다'
      When run sh -c 'node -e "const r=require(\"${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json\"); if(!Array.isArray(r)) process.exit(1)"'
      The status should eq 0
    End

    Example '최소 10개 이상 레시피가 있어야 한다'
      When run sh -c 'node -e "const r=require(\"${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json\"); if(r.length < 10) process.exit(1)"'
      The status should eq 0
    End

    Example '각 레시피에 필수 필드가 있어야 한다 (id, name, ingredients, steps)'
      When run sh -c '
        node -e "
          const r=require(\"${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json\");
          const fields=[\"id\",\"name\",\"kind\",\"time\",\"difficulty\",\"servings\",\"ingredients\",\"steps\"];
          const ok=r.every(recipe => fields.every(f => recipe[f] !== undefined));
          if(!ok) process.exit(1)
        "
      '
      The status should eq 0
    End

    Example '각 레시피 steps가 비어있지 않아야 한다'
      When run sh -c '
        node -e "
          const r=require(\"${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json\");
          const ok=r.every(recipe => Array.isArray(recipe.steps) && recipe.steps.length > 0);
          if(!ok) process.exit(1)
        "
      '
      The status should eq 0
    End

    Example 'ingredients가 { name: string } 객체 배열이어야 한다'
      When run sh -c '
        node -e "
          const r=require(\"${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json\");
          const ok=r.every(recipe =>
            Array.isArray(recipe.ingredients) &&
            recipe.ingredients.every(ing => typeof ing === \"object\" && typeof ing.name === \"string\")
          );
          if(!ok) process.exit(1)
        "
      '
      The status should eq 0
    End

    Example '1인분, 초급, 30분이내 조건을 만족해야 한다'
      When run sh -c '
        node -e "
          const r=require(\"${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json\");
          const ok=r.every(recipe =>
            recipe.servings === \"1인분\" &&
            recipe.difficulty === \"초급\" &&
            [\"15분이내\",\"30분이내\"].includes(recipe.time)
          );
          if(!ok) process.exit(1)
        "
      '
      The status should eq 0
    End
  End
End
