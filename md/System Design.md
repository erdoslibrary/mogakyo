**🏗️ Today's Kitchen: Lean System Architecture**

**## 1. Tech Stack Selection (The "Golden Path")**
• **Frontend:** Next.js 14+ (App Router) - *빠른 라우팅 및 SSR 활용*
• **Backend/BaaS:** **Supabase** - *Auth, DB, Realtime을 한 번에 해결*
• **ORM:** **Drizzle ORM** - *Prisma보다 가볍고 Supabase와의 연결이 직관적임*
• **Styling:** Tailwind CSS + Shadcn UI - *기본 컴포넌트를 빠르게 생성하여 '그럴듯한' UI 완성*

**2. Data Modeling (Minimalist ERD)**
해커톤용이므로 테이블은 딱 **3개**로 압축합니다.

| **Table** | **Fields** | **Purpose** |
| --- | --- | --- |
| **users_session** | `id`, `nickname`, `status`, `updated_at` | 실시간 상태(요리중, 먹는중 등) 동기화 |
| **chat_messages** | `id`, `nickname`, `content`, `created_at` | 실시간 채팅 데이터 저장 |
| **cook_photos** | `id`, `nickname`, `image_url`, `comment` | 최종 인증 게시판용 데이터 |

**🛠️ Step-by-Step Implementation Strategy
Phase 1: Supabase & Schema Setup (15 min)**
• **Drizzle Schema:** `schema.ts`에 위 테이블 3개를 정의하고 `npx drizzle-kit push`로 Supabase에 바로 반영합니다.
• **Realtime Enable:** Supabase Dashboard에서 `users_session`과 `chat_messages` 테이블의 **Realtime 옵션**을 반드시 켭니다. 이것이 '구현력'의 핵심입니다.
**Phase 2: Pseudo-Auth & Global State (10 min)**
• **Login Bypass:** 실제 로그인은 생략합니다. 첫 진입 시 `prompt()`나 중앙의 작은 Modal로 닉네임만 입력받아 `sessionStorage`에 저장하고, 이를 모든 API 호출의 `nickname`으로 사용합니다.
**Phase 3: The Main Dashboard (40 min)**
• **Split Layout 구현:**
    ◦ **Left (Recipe Area):** 고정된 JSON 레시피 데이터를 렌더링합니다. (드래그 가능한 스크롤 뷰)
    ◦ **Right-Top (Chat):** `supabase.channel()`을 구독하여 새로운 메시지가 올 때마다 리스트에 추가합니다.
    ◦ **Right-Bottom (Status Cards):** `users_session` 테이블을 구독하여, 다른 유저들의 상태가 변할 때마다 카드 UI가 실시간으로 갱신되게 합니다. (framer-motion을 쓰면 '구현력' 점수 폭발)

**Phase 4: Status Interaction & Vibe (30 min)**
• **State Trigger:** [요리 중], [먹는 중] 버튼 클릭 시 `upsert` 쿼리를 날려 나의 상태를 갱신합니다.
• **System Message:** 상태가 바뀔 때마다 채팅창에 `"[닉네임]님이 조리를 시작했습니다! 🔥"` 같은 시스템 메시지를 강제로 Insert 하는 로직을 넣어 실시간성을 강조합니다.

**💡 Antigravity / Vibe Coding을 위한 핵심 프롬프트 가이드**
바이브 코딩 시 `antigravity`에게 다음과 같은 맥락(Context)을 먼저 주입하십시오."Next.js App Router와 Supabase를 사용하여 실시간 요리 공유 웹을 만든다.
1. 별도의 Auth 없이 `sessionStorage`의 `nickname`을 식별자로 사용한다.
2. `users_session` 테이블은 Supabase Realtime을 통해 모든 접속자의 상태를 실시간으로 보여줘야 한다.
3. Shadcn UI의 Card와 Button 컴포넌트를 사용하여 현대적이고 깔끔한 대시보드 UI를 구성해라.
4. 상태 변경 시 시각적 피드백(애니메이션)이 반드시 포함되어야 한다."

**🚀 시니어의 마지막 조언**
**"완벽한 코드보다 완벽한 시연이 우선입니다."**
만약 채팅 서버 응답이 0.5초 늦는다면, 최적화를 고민하지 말고 UI에서 낙관적 업데이트(Optimistic UI)를 적용해 유저에게 즉각적인 반응을 보여주세요. 심사위원은 '코드의 안정성'보다 '인터랙션의 부드러움'을 보고 구현력을 평가합니다.
이제 바로 코딩 시작하시겠습니까? 아니면 특정 컴포넌트(예: 실시간 상태 카드)의 상세 로직이 더 필요하신가요?