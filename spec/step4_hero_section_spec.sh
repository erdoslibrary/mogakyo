#!/usr/bin/env sh
# Step 4 spec: HeroSection이 recipeName prop을 받는지 검증

Describe 'components/HeroSection.tsx'
  Describe 'props 인터페이스'
    Example 'recipeName prop을 받아야 한다'
      When run sh -c 'grep -q "recipeName" "${SHELLSPEC_PROJECT_ROOT}/components/HeroSection.tsx"'
      The status should eq 0
    End

    Example '하드코딩된 [김치볶음밥] 텍스트가 없어야 한다'
      When run sh -c '! grep -q "\[김치볶음밥\]" "${SHELLSPEC_PROJECT_ROOT}/components/HeroSection.tsx"'
      The status should eq 0
    End

    Example 'recipeName을 동적으로 렌더링해야 한다'
      When run sh -c 'grep -q "{recipeName}" "${SHELLSPEC_PROJECT_ROOT}/components/HeroSection.tsx"'
      The status should eq 0
    End
  End
End
