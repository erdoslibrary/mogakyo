# Feature: 오늘의 요리 추천 (Daily Recipe Recommendation)

## 개요

매일 자동으로 바뀌는 요리 메뉴와 레시피를 제공하는 기능.  
현재는 `김치볶음밥`이 모든 코드에 하드코딩되어 있으며, 이를 날짜 기반으로 동적 제공하는 구조로 전환한다.

---

## 현재 상태 (AS-IS)

| 위치 | 현재 코드 |
|------|-----------|
| `components/HeroSection.tsx` | `[김치볶음밥]` 텍스트 하드코딩, `/hero-food.png` 고정 |
| `components/RecipePanel.tsx` | `INGREDIENTS`, `STEPS` 배열 하드코딩 |
| `recipe_data/` | `TB_RECIPE_SEARCH_251231.csv` (14MB, CP949 인코딩) |

### CSV 데이터 구조

| 컬럼 | 설명 | 예시 |
|------|------|------|
| `CKG_NM` | 요리 이름 | 소고기미역국 |
| `CKG_MTRL_CN` | 재료 목록 (`|` 구분) | `[재료] 소고기100g\| 불린미역50g\|...` |
| `CKG_IPDC` | 요리 설명 (단계 아님) | "후기이유식으로 소고기와 미역으로..." |
| `CKG_MTH_ACTO_NM` | 조리방법 | 끓이기, 볶기 |
| `CKG_KND_ACTO_NM` | 요리 종류 | 국/탕, 찌개, 볶음 |
| `CKG_INBUN_NM` | 인분 | 1인분, 2인분 |
| `CKG_DODF_NM` | 난이도 | 초급, 중급 |
| `CKG_TIME_NM` | 조리시간 | 15분이내, 30분이내 |

**핵심 문제:** CSV에 재료와 설명은 있지만 **단계별 STEPS가 없다.**

---

## 설계 결정 (TO-BE)

### 레시피 데이터 전략: 직접 큐레이션

- CSV에서 `1인분 + 초급 + 30분이내` 조건으로 레시피 후보 필터링
- 대표 레시피 10~15개를 직접 선정하여 STEPS까지 작성
- `recipe_data/recipes.json`으로 저장

```json
[
  {
    "id": 1,
    "name": "김치볶음밥",
    "kind": "볶음",
    "time": "15분이내",
    "difficulty": "초급",
    "servings": "1인분",
    "ingredients": [
      { "name": "신김치 1컵" },
      { "name": "밥 1공기" },
      { "name": "계란 1개" },
      { "name": "참기름 1스푼" }
    ],
    "steps": [
      "팬에 기름을 두르고 파를 볶아 파기름을 냅니다.",
      "잘게 썬 신김치를 넣고 함께 볶아줍니다. (설탕 한 꼬집 추가)",
      "밥을 넣고 주걱으로 가르듯 볶아줍니다.",
      "참기름을 두르고 계란 후라이를 올려 완성합니다."
    ]
  }
]
```

### 오늘의 메뉴 선택 로직

```ts
// lib/recipe.ts
function getTodayRecipe() {
  const dayOfYear = getDayOfYear(new Date());
  return recipes[dayOfYear % recipes.length];
}
```

- 같은 날은 모든 유저에게 동일한 메뉴 제공 (결정론적)
- 서버/클라이언트 모두에서 동작 가능 (외부 API 호출 없음)

---

## 구현 범위

### 수정 파일
| 파일 | 변경 내용 |
|------|-----------|
| `components/HeroSection.tsx` | 요리명을 props로 받아 동적 렌더링 |
| `components/RecipePanel.tsx` | `INGREDIENTS`, `STEPS`를 props로 받아 동적 렌더링 |
| `app/page.tsx` | `getTodayRecipe()` 호출 후 하위 컴포넌트에 전달 |

### 신규 파일
| 파일 | 역할 |
|------|------|
| `recipe_data/recipes.json` | 큐레이션된 레시피 10~15개 |
| `lib/recipe.ts` | `getTodayRecipe()` 함수 |

---

## 검증 방법

1. `getTodayRecipe()` 단독 호출 → 오늘 날짜에 맞는 레시피 반환 확인
2. 날짜 인덱스 수동 변경 → 다른 레시피 렌더링 확인
3. HeroSection 요리명이 recipes.json과 일치하는지 확인
4. RecipePanel 재료/단계가 동적으로 표시되는지 확인
