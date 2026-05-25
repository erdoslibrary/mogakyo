# CLAUDE.md — 오늘의 주방 (Today's Kitchen)

## 현재 작업: feat/recipe

구현 대상: `md/feature_recipe_recommendation.md`  
절대 수정 금지: `ChatRoom.tsx`, `UserBoard.tsx`, `LivePanel.tsx`, `hooks/useChatMessages.ts`, `hooks/useUserSession.ts`

---

## 프로젝트 개요

1인 가구를 위한 실시간 소셜 요리 플랫폼. 닉네임만으로 진입하고, Supabase Realtime으로 다른 유저의 요리 상태를 공유한다.

- **Live URL:** https://todays-kitchen.vercel.app
- **배포:** Vercel (GitHub Actions CI/CD, `main` 푸시 시 자동 배포)

## Git 브랜치 규칙

**`main` 브랜치에 직접 커밋/푸시 금지.** 모든 작업은 feature 브랜치에서 시작한다.

```bash
git checkout -b feat/내작업이름
# 작업 후
git push origin feat/내작업이름
# PR → main 머지
```

현재 작업 브랜치: `feat/recipe`

## 기술 스택

| 영역 | 기술 |
|------|------|
| Framework | Next.js 16 (App Router) |
| Language | TypeScript |
| Styling | Tailwind CSS v4 |
| Animation | Framer Motion |
| BaaS/DB | Supabase (PostgreSQL + Realtime) |
| ORM | Drizzle ORM |
| Package Manager | pnpm |
| Deployment | Vercel |
| CI/CD | GitHub Actions |

## 인증 방식

Auth 없음. 닉네임 입력 → `sessionStorage`에 저장 → 모든 API 호출에서 `nickname`을 식별자로 사용한다.

```ts
// 닉네임 읽기
const nickname = sessionStorage.getItem("nickname");

// NicknameModal.tsx 에서 입력 후 저장
sessionStorage.setItem("nickname", nickname);
```

## 데이터베이스 스키마

Drizzle 스키마: [lib/db/schema.ts](lib/db/schema.ts)

### users_session
| 컬럼 | 타입 | 설명 |
|------|------|------|
| id | uuid PK | |
| nickname | text UNIQUE | 유저 식별자 |
| status | enum | `cooking` \| `eating` \| `finished` |
| updated_at | timestamptz | 상태 변경 시각 |

### chat_messages
| 컬럼 | 타입 | 설명 |
|------|------|------|
| id | uuid PK | |
| nickname | text | 발신자 |
| content | text | 메시지 내용 |
| type | enum | `user` \| `system` |
| created_at | timestamptz | |

### cook_photos
| 컬럼 | 타입 | 설명 |
|------|------|------|
| id | uuid PK | |
| nickname | text | 업로더 |
| image_url | text | 이미지 URL |
| comment | text | 코멘트 |

Supabase Dashboard에서 `users_session`과 `chat_messages` 테이블의 **Realtime이 활성화** 되어 있어야 한다.

스키마 변경 시:
```bash
npx drizzle-kit push   # Supabase에 직접 반영
```

## 프로젝트 구조

```
app/
  layout.tsx          # 루트 레이아웃
  page.tsx            # 메인 페이지 (HeroSection → 메인 워크스페이스)
  globals.css

components/
  NicknameModal.tsx   # 닉네임 입력 모달 (첫 진입 시)
  HeroSection.tsx     # 랜딩 히어로 (오늘의 메뉴 고정 표시)
  LivePanel.tsx       # 메인 워크스페이스 (레시피 + 채팅 + 유저보드)
  RecipePanel.tsx     # 좌측: 인터랙티브 레시피 체크리스트
  ChatRoom.tsx        # 우측 상단: 실시간 채팅
  UserBoard.tsx       # 우측 하단: 실시간 유저 상태 카드
  Sidebar.tsx         # 사이드바

hooks/
  useUserSession.ts   # users_session Realtime 구독 + changeStatus
  useChatMessages.ts  # chat_messages Realtime 구독 + 메시지 전송
  useStatusTransition.ts  # 상태 전환 시 애니메이션/시스템 메시지

lib/
  supabase.ts         # createClient() — 브라우저용 Supabase 클라이언트
  db/schema.ts        # Drizzle 스키마 정의
  utils.ts            # cn() 유틸 (clsx + tailwind-merge)
```

## Supabase Realtime 패턴

```ts
// 채널 구독 기본 패턴
const channel = supabase
  .channel("channel_name")
  .on("postgres_changes", { event: "*", schema: "public", table: "테이블명" }, handler)
  .subscribe();

// 정리
return () => { supabase.removeChannel(channel); };
```

Realtime 구독은 항상 `useEffect` cleanup에서 `removeChannel`을 호출한다.

## Optimistic UI

상태 변경 및 메시지 전송은 서버 응답을 기다리지 않고 UI를 먼저 업데이트한다 (`useUserSession.ts`의 `changeStatus` 참고). 서버 에러 시 롤백 로직은 현재 없음 (해커톤 범위).

## 환경 변수

`.env.local` 파일 (로컬 개발용, 커밋하지 말 것):
```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
```

CI/CD는 GitHub Secrets에서 주입됨 (`VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`, `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`).

## 로컬 개발

```bash
pnpm install
pnpm dev       # http://localhost:3000
pnpm lint      # ESLint 검사 (CI와 동일)
pnpm build     # 프로덕션 빌드 확인
```

## 핵심 UX 동작

- **닉네임 중복**: 같은 닉네임으로 재진입 시 기존 세션을 `cooking` 상태로 업데이트 (INSERT 아님)
- **시스템 메시지**: 상태 변경 시 `type: "system"` 메시지를 `chat_messages`에 INSERT하여 채팅창에 표시
- **식사 모드 오버레이**: `eating` 상태일 때 앰버 톤 오버레이 적용
- **설거지 필터**: `finished` 상태 유저에게 그레이스케일 필터 적용
- **레시피**: 하드코딩된 JSON (DB 조회 없음)
