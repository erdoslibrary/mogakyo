# SDD + TDD 개발 플로우 가이드

> 이번 `feat/recipe` 구현에서 실제로 사용한 방식을 초보자도 이해할 수 있도록 정리한 문서입니다.

---

## 목차

1. [전체 그림 먼저 보기](#전체-그림-먼저-보기)
2. [SDD란 무엇인가](#sdd란-무엇인가-specification-driven-development)
3. [TDD란 무엇인가](#tdd란-무엇인가-test-driven-development)
4. [이번 프로젝트에서 실제로 한 일](#이번-프로젝트에서-실제로-한-일)
5. [SDD + TDD를 함께 쓰면 왜 좋은가](#sdd--tdd를-함께-쓰면-왜-좋은가)
6. [도구 설명: speckit + ShellSpec](#도구-설명-speckit--shellspec)
7. [초보자를 위한 핵심 요약](#초보자를-위한-핵심-요약)

---

## 전체 그림 먼저 보기

보통 개발을 이렇게 합니다:

```
요구사항 → 코드 작성 → "잘 됐겠지?" → 버그 발견 → 수정 반복
```

SDD + TDD를 쓰면 이렇게 바뀝니다:

```
요구사항 → 계약(타입) 정의 → 실패하는 테스트 작성 → 코드 작성 → 테스트 통과 → 커밋
```

두 방식의 핵심 차이는 **"코드를 짜기 전에 무엇을 만들어야 하는지를 먼저 정의한다"** 는 것입니다.

---

## SDD란 무엇인가 (Specification-Driven Development)

### 한 줄 설명

> **"무엇을 만들지 문서와 타입으로 먼저 정의하고, 그것을 기준으로 개발한다."**

### 비유로 이해하기

건물을 짓는다고 생각해보세요.

- **설계도 없이 짓기 (일반 개발)**: 일단 벽을 세우고 나중에 문이 어디 들어갈지 생각한다. 나중에 문 자리에 기둥이 있어서 뜯어내야 한다.
- **설계도 먼저 (SDD)**: 설계도를 먼저 그리고, 모든 팀원이 같은 설계도를 보고 작업한다. 서로 다른 팀이 작업해도 딱 맞아떨어진다.

### 이번 프로젝트에서 SDD가 적용된 부분

**1단계: 스펙 문서 작성 (`feature_recipe_recommendation.md`)**

개발 전에 이런 내용을 먼저 작성했습니다:

- 어떤 데이터 구조를 쓸 것인가 → `Recipe` JSON 구조 정의
- 어떤 함수가 필요한가 → `getTodayRecipe()` 동작 방식 정의
- 어떤 컴포넌트를 수정할 것인가 → `HeroSection`, `RecipePanel`, `page.tsx`

**2단계: 타입 계약 파일 작성 (`lib/types.ts`)**

```typescript
// 코드를 한 줄도 짜기 전에 먼저 만든 파일
export interface Recipe {
  id: number;
  name: string;
  kind: string;
  time: string;
  difficulty: string;
  servings: string;
  ingredients: { name: string }[];  // 구조를 계약으로 고정
  steps: string[];
}
```

이 타입 파일은 **계약서**입니다. `recipes.json`, `lib/recipe.ts`, `RecipePanel.tsx`, `page.tsx` — 모든 파일이 이 계약을 따라야 합니다. 어느 하나가 어긋나면 TypeScript가 즉시 에러를 냅니다.

**왜 타입을 먼저 쓰는가?**

타입이 없으면 이런 일이 생깁니다:
```
recipes.json에서 ingredients를 string[]으로 저장
→ RecipePanel이 { name: string }[] 형태를 기대
→ 런타임에서 undefined 에러 발생
→ 어디서 잘못됐는지 찾기 어려움
```

타입을 먼저 정의하면:
```
lib/types.ts에서 ingredients: { name: string }[] 로 정의
→ recipes.json, recipe.ts, RecipePanel.tsx 모두 이 타입을 따름
→ 어긋나면 코드 작성 시점에 바로 에러 표시
→ 런타임까지 가지 않고 미리 잡힘
```

---

## TDD란 무엇인가 (Test-Driven Development)

### 한 줄 설명

> **"코드를 짜기 전에 테스트를 먼저 작성하고, 테스트를 통과하도록 코드를 짠다."**

### TDD의 3단계 사이클: Red → Green → Refactor

```
🔴 RED    → 실패하는 테스트 작성 (아직 코드가 없으니 당연히 실패)
🟢 GREEN  → 테스트를 통과하는 최소한의 코드 작성
🔵 REFACTOR → 코드를 개선하되 테스트는 계속 통과
```

### 비유로 이해하기

요리 레시피를 검수하는 상황입니다:

- **일반 방식**: 요리 완성 → 맛있나요? → (별로면) 다시 만들기
- **TDD 방식**: 평가 기준 먼저 정함 (간이 딱 맞아야 함, 색이 노릇해야 함) → 그 기준을 충족하는 요리 → 기준 통과 확인

TDD에서 테스트가 **요리의 평가 기준** 역할을 합니다.

### 이번 프로젝트에서 TDD가 적용된 순서

**Step 1: `recipes.json` 예시**

```bash
# 1. RED: 테스트 먼저 작성 (이 시점에 recipes.json은 존재하지 않음)
# spec/step1_recipes_json_spec.sh
Example '파일이 있어야 한다'
  When run sh -c '[ -f "${SHELLSPEC_PROJECT_ROOT}/recipe_data/recipes.json" ]'
  The status should eq 0
End

# 테스트 실행 → 당연히 실패 (RED)
$ shellspec spec/step1_recipes_json_spec.sh
# 6 examples, 6 failures  ← 예상된 실패

# 2. GREEN: recipes.json 작성
# (18개 레시피 데이터 작성)

# 3. 테스트 다시 실행 → 통과 (GREEN)
$ shellspec spec/step1_recipes_json_spec.sh
# 7 examples, 0 failures  ✅

# 4. COMMIT
$ git commit -m "feat: add curated recipes.json"
```

---

## 이번 프로젝트에서 실제로 한 일

### 전체 흐름도

```
[사전 설정]
    ↓
lib/types.ts 작성      ← SDD: 계약 정의
    ↓
spec/ 파일들 작성       ← TDD: 기준 먼저 정의
    ↓
┌─────────────────────────────────────────────────────┐
│  Step 1: recipes.json                               │
│  spec → RED → 데이터 작성 → GREEN → commit          │
├─────────────────────────────────────────────────────┤
│  Step 2: lib/recipe.ts                              │
│  spec → RED → 함수 구현 → GREEN → commit            │
├─────────────────────────────────────────────────────┤
│  Step 3: RecipePanel.tsx                            │
│  spec → RED → props 전환 → GREEN → commit           │
├─────────────────────────────────────────────────────┤
│  Step 4: HeroSection.tsx                            │
│  spec → RED → props 전환 → GREEN → commit           │
├─────────────────────────────────────────────────────┤
│  Step 5: app/page.tsx (최종 배선)                   │
│  spec → RED → 연결 → GREEN → commit                 │
└─────────────────────────────────────────────────────┘
    ↓
전체 스펙 실행: 24 examples, 0 failures ✅
```

### 각 단계별 스펙 파일 역할

| 파일 | 검증 내용 |
|------|-----------|
| `step1_recipes_json_spec.sh` | 파일 존재, JSON 배열 여부, 10개 이상, 필수 필드, steps 비어있지 않음, 포맷 조건 |
| `step2_recipe_lib_spec.sh` | 파일 존재, export 함수명, 날짜 로직 포함, recipes.json import, tsc 통과 |
| `step3_recipe_panel_spec.sh` | ingredients/steps prop 존재, 하드코딩 상수 없음 |
| `step4_hero_section_spec.sh` | recipeName prop 존재, 하드코딩 텍스트 없음, 동적 렌더링 |
| `step5_build_spec.sh` | 금지 파일 미수정, tsc --noEmit 전체 통과, 배선 완료 확인 |

### 세션 격리의 의미

`implementation_strategy_recipe.md`에서 각 단계를 별도 세션으로 분리하도록 설계한 이유:

Claude(AI)는 한 세션에 너무 많은 파일이 쌓이면 관련 없는 코드를 수정하는 경향이 있습니다. 예를 들어 RecipePanel을 수정하다가 ChatRoom까지 손대는 식입니다.

- **CLAUDE.md 가드**: `ChatRoom.tsx`, `UserBoard.tsx` 등 절대 수정 금지 목록을 최상단에 명시
- **스펙 파일**: 각 단계가 정확히 어떤 파일만 변경해야 하는지를 코드로 검증
- **단계별 커밋**: 각 단계가 끝나면 즉시 커밋 → 다음 단계에서 앞 단계를 건드리면 git diff로 바로 감지

---

## SDD + TDD를 함께 쓰면 왜 좋은가

### 문제 1: "이게 맞게 만들어진 건가?" 불안감

**SDD 없이**: 코드를 완성했는데 "이게 스펙대로 만든 게 맞나?" 를 항상 의심해야 합니다.

**SDD 있으면**: `lib/types.ts`가 계약입니다. TypeScript가 계약을 어긴 코드를 저장하는 순간 에러를 냅니다. 계약을 지키는 한 올바른 방향으로 가고 있습니다.

```
// 이 코드는 저장 즉시 에러
const recipe = getTodayRecipe();
<RecipePanel ingredients={recipe.name} />  // ❌ string을 넘기면 즉시 에러 표시
//                                              ↑ ingredients는 { name: string }[] 여야 함
```

### 문제 2: "고쳤는데 다른 게 망가졌나?" 공포

코드를 수정했을 때 다른 부분이 망가지는 것을 **회귀(regression)** 라고 합니다.

**TDD 없이**: 수정 후 손으로 클릭해가며 확인. 확인 못 한 부분에서 나중에 버그 발견.

**TDD 있으면**: 수정 후 `shellspec spec/` 한 줄 실행. 24개 테스트가 0.2초 안에 전부 통과하는지 확인.

```bash
# RecipePanel 수정 후 전체 확인
$ shellspec spec/
24 examples, 0 failures  ✅  ← 다른 부분 아무것도 망가지지 않았다는 확신
```

### 문제 3: "내가 뭘 만들어야 하는지 모르겠다"

**TDD 없이**: 막연하게 코드를 짜다 보면 방향을 잃거나 과도하게 만들게 됩니다.

**TDD 있으면**: 테스트가 명확한 목표를 줍니다. 테스트가 통과하면 그 단계는 끝입니다.

```bash
# Step 2의 목표는 딱 이것뿐입니다:
# 1. lib/recipe.ts 파일이 존재하는가?
# 2. getTodayRecipe가 export되어 있는가?
# 3. 날짜 기반 로직이 있는가?
# 4. recipes.json을 import하는가?
# 5. tsc --noEmit이 통과하는가?
# → 이 5가지만 통과하면 Step 2 완료. 그 이상은 불필요.
```

### 문제 4: "다른 사람이 내 코드를 망가뜨릴까봐 걱정된다"

팀 프로젝트에서 다른 사람이 기능을 추가하다가 내가 만든 것을 망가뜨릴 수 있습니다.

**테스트 없으면**: 배포 후에야 "어? 레시피가 안 나오네" 발견.

**테스트 있으면**: PR 머지 전에 CI가 `shellspec spec/` 실행. 실패하면 머지 불가.

### 문제 5: "이 코드가 왜 이렇게 만들어졌는지 모르겠다"

6개월 뒤 코드를 다시 보면 "왜 이렇게 만들었지?" 라는 상황이 옵니다.

**테스트가 문서 역할을 합니다:**

```bash
# spec/step1_recipes_json_spec.sh 를 읽으면 알 수 있는 것:
# → recipes.json은 배열이어야 한다
# → 최소 10개 이상이어야 한다
# → 모든 레시피는 1인분, 초급, 30분이내여야 한다
# → ingredients는 { name: string } 객체 배열이어야 한다
```

이 스펙 파일 자체가 "왜 이 데이터가 이런 구조인가" 를 설명합니다.

---

## 도구 설명: speckit + ShellSpec

### ShellSpec이란?

Shell 스크립트로 테스트를 작성하는 BDD(Behavior-Driven Development) 프레임워크입니다.

BDD는 TDD의 발전형으로, 테스트를 "기능의 동작을 서술하는 방식" 으로 작성합니다:

```bash
# 일반 테스트 (무슨 의미인지 바로 모름)
assert_equal 0 $?

# BDD 스타일 (자연어에 가깝게 읽힘)
Describe 'recipes.json'
  Example '최소 10개 이상 레시피가 있어야 한다'
    When run sh -c 'node -e "const r=require(...); if(r.length < 10) process.exit(1)"'
    The status should eq 0
  End
End
```

`Describe` (무엇을), `Example` (어떤 경우에), `When run` (이것을 실행하면), `The status should` (결과가 어때야 하는가) — 이 구조 덕분에 테스트가 **요구사항 명세서**처럼 읽힙니다.

### speckit이란?

ShellSpec 기반의 검증 툴킷입니다. git, eslint, prettier 등 공통 도구들의 검증 스펙을 미리 만들어 제공합니다. 이번 프로젝트에서는 `spec_helper.sh`에서 speckit 라이브러리를 로드하여 공통 유틸리티를 활용했습니다.

### .shellspec 파일의 역할

프로젝트 루트에 `.shellspec` 파일이 있으면 ShellSpec이 "이 디렉토리가 프로젝트 루트" 라고 인식합니다.

```
# .shellspec
--require spec_helper
```

`--require spec_helper` 는 모든 스펙 파일 실행 전에 `spec/spec_helper.sh` 를 먼저 로드하라는 의미입니다. `spec_helper.sh`에서 Node 버전 PATH 설정 같은 공통 환경을 설정합니다.

---

## 초보자를 위한 핵심 요약

### SDD를 한 마디로

> **"설계도(타입)를 먼저 그리고, 모든 코드가 그 설계도를 따르도록 강제한다."**

타입 파일(`lib/types.ts`)이 설계도입니다. TypeScript가 경찰 역할을 합니다.

### TDD를 한 마디로

> **"합격 기준을 먼저 정하고, 기준을 통과하도록 만든다."**

스펙 파일(`spec/*.sh`)이 합격 기준입니다. `shellspec spec/`이 시험관 역할을 합니다.

### 이 둘을 함께 쓰는 이유

| | SDD만 | TDD만 | SDD + TDD |
|--|------|------|-----------|
| 타입 안전성 | ✅ | ❌ | ✅ |
| 동작 검증 | ❌ | ✅ | ✅ |
| 회귀 방지 | 부분적 | ✅ | ✅ |
| 요구사항 추적 | ✅ | ✅ | ✅✅ |
| 문서화 효과 | ✅ (타입) | ✅ (스펙) | ✅✅ (타입+스펙) |

### 이번 프로젝트 최종 결과

```bash
$ shellspec spec/

Running: /bin/sh [sh]
........................

Finished in 1.78 seconds
24 examples, 0 failures  ✅
```

24개의 테스트가 전부 통과한다는 것은:
- `recipes.json`이 올바른 구조를 갖췄다
- `getTodayRecipe()`가 올바르게 구현됐다
- RecipePanel과 HeroSection이 props를 받도록 수정됐다
- 금지된 파일(ChatRoom 등)은 건드리지 않았다
- TypeScript 컴파일이 에러 없이 통과한다

…는 사실을 **코드가 스스로 증명**합니다. "잘 됐겠지?" 가 아니라 "증명됐다" 입니다.
