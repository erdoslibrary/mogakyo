# Feature: 요리 완료 사진 인증 + My Kitchen 갤러리

## 개요

레시피 전 단계 완료 시 요리 사진을 업로드하고,  
내가 완성한 요리 사진을 My Kitchen 갤러리에서 모아볼 수 있는 기능.

---

## 현재 상태 (AS-IS)

- `cook_photos` 테이블이 `System Design.md`에 계획되어 있으나 **미구현**
- `lib/db/schema.ts`에 테이블 정의 없음
- 사진 업로드 컴포넌트 없음
- Supabase Storage 버킷 없음
- 갤러리 컴포넌트 없음

---

## UX 플로우

```
RecipePanel에서 모든 단계 체크 완료
           ↓
  "요리 완성!" 축하 배너 표시 (기존)
           ↓
  [사진 인증하기] 버튼 등장 ← 신규
           ↓
    PhotoUploadModal 팝업
      - 사진 파일 선택
      - 코멘트 입력 (optional)
      - [업로드] 버튼
           ↓
  Supabase Storage 업로드
  cook_photos 테이블 INSERT
           ↓
  My Kitchen 갤러리에 즉시 반영
```

---

## 설계 결정

| 항목 | 결정 | 이유 |
|------|------|------|
| 업로드 트리거 | 레시피 완료 버튼에 통합 | 자연스러운 UX 흐름 |
| 갤러리 범위 | 내 사진만 (닉네임 기준 필터) | 개인 기록 느낌 강화 |
| 갤러리 위치 | HeroSection 아래 별도 섹션 | 스크롤 흐름 자연스러움 |

---

## 데이터 설계

### DB 스키마 추가 (`lib/db/schema.ts`)

```ts
export const cookPhotos = pgTable("cook_photos", {
  id: uuid("id").defaultRandom().primaryKey(),
  nickname: text("nickname").notNull(),
  image_url: text("image_url").notNull(),
  comment: text("comment"),
  created_at: timestamp("created_at", { withTimezone: true }).defaultNow(),
});
```

### Supabase Storage

- 버킷명: `cook-photos`
- 접근 권한: Public read (이미지 URL로 직접 접근)
- 업로드 경로: `{nickname}/{timestamp}.{ext}`

---

## 구현 범위

### 수정 파일
| 파일 | 변경 내용 |
|------|-----------|
| `lib/db/schema.ts` | `cookPhotos` 테이블 추가 |
| `components/RecipePanel.tsx` | 전 단계 완료 시 PhotoUploadModal 트리거 |
| `app/page.tsx` | My Kitchen 갤러리 섹션 추가 |

### 신규 파일
| 파일 | 역할 |
|------|------|
| `components/PhotoUploadModal.tsx` | 사진 선택 + 코멘트 입력 + 업로드 UI |
| `components/MyKitchenGallery.tsx` | 닉네임 기준 사진 그리드 |
| `hooks/useCookPhotos.ts` | Storage 업로드 + DB INSERT + 사진 조회 |

### 인프라 작업
| 작업 | 방법 |
|------|------|
| DB 마이그레이션 | `npx drizzle-kit push` |
| Storage 버킷 생성 | Supabase Dashboard에서 수동 생성 |
| Realtime (선택) | cook_photos 테이블 Realtime 활성화 |

---

## 컴포넌트 구조 스케치

### PhotoUploadModal
```
┌──────────────────────────────┐
│  🎉 요리 완성을 기록해보세요!  │
│                              │
│  [사진 선택하기]              │
│  ┌──────────────────────┐   │
│  │   미리보기 이미지      │   │
│  └──────────────────────┘   │
│                              │
│  코멘트: [________________]  │
│                              │
│  [건너뛰기]  [갤러리에 등록]  │
└──────────────────────────────┘
```

### MyKitchenGallery
```
┌─────────────────────────────────────────┐
│  📸 My Kitchen                          │
│                                         │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐  │
│  │ 사진 │ │ 사진 │ │ 사진 │ │ 사진 │  │
│  └──────┘ └──────┘ └──────┘ └──────┘  │
│  김치볶음밥  된장찌개  계란볶음밥  ...   │
└─────────────────────────────────────────┘
```

---

## 검증 방법

1. RecipePanel 전 단계 체크 → `[사진 인증하기]` 버튼 등장 확인
2. 사진 선택 + 업로드 → Supabase Storage `cook-photos` 버킷에 파일 존재 확인
3. `cook_photos` 테이블에 레코드 INSERT 확인
4. My Kitchen 갤러리에 내 닉네임 사진만 표시되는지 확인
5. 다른 닉네임으로 접속 시 갤러리 비어있는지 확인
