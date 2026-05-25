# 구현 전략: 오늘의 요리 추천 (feat/recipe)

> 컨텍스트 오염 없이 `feature_recipe_recommendation.md`를 구현하기 위한 단계별 전략

---

## 컨텍스트 오염의 원인

Claude는 한 세션에 너무 많은 파일이 쌓이면 관계없는 코드를 참조해 엉뚱한 수정을 한다.  
이 기능의 주요 오염 위험 요소:

- 14MB CSV 파일을 한 번에 로드 시도
- RecipePanel 수정 중 ChatRoom 등 무관한 컴포넌트까지 연쇄 수정
- 데이터 작업과 컴포넌트 수정을 같은 세션에서 혼합

---

## 파일 의존 관계

```
recipes.json          (의존성 없음 — 순수 데이터)
    ↓
lib/recipe.ts         (recipes.json 타입만 참조)
    ↓
RecipePanel.tsx       (recipe.ts 반환값 타입만 필요)
HeroSection.tsx       (요리명 string만 필요)
    ↓
app/page.tsx          (위 전부 연결)
```

**이 순서대로 세션을 분리**하면 각 세션의 컨텍스트가 최소화된다.

---

## CLAUDE.md 사전 설정

구현 시작 전 `CLAUDE.md` 상단에 아래 내용을 추가한다.  
세션이 바뀌어도 Claude가 작업 범위를 벗어나지 않는다.

```markdown
## 현재 작업: feat/recipe
구현 대상: md/feature_recipe_recommendation.md
절대 수정 금지: ChatRoom.tsx, UserBoard.tsx, LivePanel.tsx, hooks/useChatMessages.ts, hooks/useUserSession.ts
```

---

## Step 1 — recipes.json 큐레이션

**세션 전략:** 독립 세션 / Claude가 읽는 파일: 없음

CSV(14MB)를 Claude에게 직접 읽히지 않는다. 조건만 텍스트로 전달한다.

```
"아래 조건에 맞는 한국 가정식 레시피 12개를
md/feature_recipe_recommendation.md의 JSON 구조대로 작성해줘.

조건: 1인분, 초급, 30분 이내, 자취생 친화
저장 위치: recipe_data/recipes.json"
```

완료 후:
```bash
git add recipe_data/recipes.json
git commit -m "feat: add curated recipes.json (12 recipes)"
```

---

## Step 2 — lib/recipe.ts 생성

**세션 전략:** 독립 세션 (또는 `/clear` 후) / Claude가 읽는 파일: `recipes.json`

```
"recipe_data/recipes.json을 읽고,
md/feature_recipe_recommendation.md의 getTodayRecipe() 스펙대로
lib/recipe.ts를 작성해줘. 다른 파일은 건드리지 마."
```

구현 목표:
```ts
// lib/recipe.ts
export function getTodayRecipe() {
  const dayOfYear = getDayOfYear(new Date());
  return recipes[dayOfYear % recipes.length];
}
```

완료 후:
```bash
git add lib/recipe.ts
git commit -m "feat: add getTodayRecipe() logic"
```

---

## Step 3 — RecipePanel.tsx 수정

**세션 전략:** `/clear` 후 / Claude가 읽는 파일: `RecipePanel.tsx`, `lib/recipe.ts`

```
"components/RecipePanel.tsx와 lib/recipe.ts만 읽어.
RecipePanel이 recipe prop을 받도록 수정해줘.
다른 컴포넌트나 파일은 절대 건드리지 마."
```

> **핵심:** "다른 파일은 건드리지 마" 명시가 필수.  
> Claude는 제약을 주지 않으면 관련 파일을 알아서 수정하려 한다.

완료 후:
```bash
git add components/RecipePanel.tsx
git commit -m "feat: make RecipePanel accept recipe prop"
```

---

## Step 4 — HeroSection.tsx 수정

**세션 전략:** `/clear` 후 / Claude가 읽는 파일: `HeroSection.tsx`

```
"components/HeroSection.tsx만 수정해.
요리명(name: string)을 props로 받아 동적으로 표시하도록 변경.
다른 파일은 건드리지 마."
```

완료 후:
```bash
git add components/HeroSection.tsx
git commit -m "feat: make HeroSection accept recipeName prop"
```

---

## Step 5 — app/page.tsx 배선 (최종 연결)

**세션 전략:** `/clear` 후 / Claude가 읽는 파일: `page.tsx`, `recipe.ts`, `RecipePanel.tsx`, `HeroSection.tsx`

```
"app/page.tsx, lib/recipe.ts, components/RecipePanel.tsx,
components/HeroSection.tsx를 읽고
getTodayRecipe() 결과를 하위 컴포넌트에 연결해줘."
```

이 세션만 여러 파일을 참조한다. 앞 단계에서 각 파일이 완성되어 있으므로 배선만 하면 된다.

완료 후:
```bash
git add app/page.tsx
git commit -m "feat: wire getTodayRecipe to HeroSection and RecipePanel"
```

---

## 단계별 요약표

| 단계 | 대상 파일 | 세션 전략 | Claude가 읽는 파일 |
|------|-----------|-----------|-------------------|
| 1 | `recipe_data/recipes.json` | 독립 세션 | 없음 |
| 2 | `lib/recipe.ts` | `/clear` 후 | `recipes.json` |
| 3 | `RecipePanel.tsx` | `/clear` 후 | `RecipePanel.tsx`, `recipe.ts` |
| 4 | `HeroSection.tsx` | `/clear` 후 | `HeroSection.tsx` |
| 5 | `app/page.tsx` | `/clear` 후 | 위 4개 파일 |

---

## 공통 프롬프트 규칙

모든 세션에서 아래 문장을 프롬프트 끝에 붙인다:

```
수정 범위를 벗어나면 안 된다.
변경 전 반드시 해당 파일을 먼저 읽어라.
완료 후 변경된 파일 목록만 알려줘.
```
