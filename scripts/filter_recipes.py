"""
CSV에서 자취생 친화 레시피 후보를 필터링해 compact JSON으로 출력.

조건: 1인분 + 초급 + (15분이내 or 30분이내)
정렬: 인기순(INQ_CNT) 내림차순
출력: recipe_data/candidates.json (Step 2에서 Claude에게 붙여넣을 파일)
"""

import csv
import json
import re
import sys
from pathlib import Path

CSV_PATH = Path(__file__).parent.parent / "recipe_data" / "TB_RECIPE_SEARCH_251231.csv"
OUT_PATH = Path(__file__).parent.parent / "recipe_data" / "candidates.json"
TOP_N = int(sys.argv[1]) if len(sys.argv) > 1 else 20

# 자취생 비친화 키워드 (재료가 너무 특수한 것)
EXCLUDE_KEYWORDS = ["사골", "전복", "랍스터", "송로버섯", "문어"]

# 한국 가정식으로 볼 수 있는 종류 우선 (퓨전/양식도 허용하되 가중치 낮춤)
PREFER_KINDS = {"밥/죽/떡", "국/탕", "찌개", "볶음", "반찬", "면/만두", "기타"}


def parse_ingredients(raw: str) -> list[str]:
    """'[재료] A| B| [양념] C| D' → ['A', 'B', 'C', 'D']"""
    # 섹션 헤더 제거: [재료], [양념], [꾸미 재료] 등
    cleaned = re.sub(r'\[[^\]]+\]', '', raw)
    items = [item.strip() for item in cleaned.split('|')]
    return [item for item in items if item]


def score(row: dict) -> int:
    """인기(INQ_CNT) 기준. 선호 종류면 보너스."""
    try:
        base = int(row.get("INQ_CNT", 0))
    except ValueError:
        base = 0
    kind = row.get("CKG_KND_ACTO_NM", "")
    return base + (500 if kind in PREFER_KINDS else 0)


def main():
    candidates = []
    seen_names = set()

    with open(CSV_PATH, encoding="cp949", errors="replace") as f:
        reader = csv.DictReader(f)
        for row in reader:
            if row.get("CKG_INBUN_NM") != "1인분":
                continue
            if row.get("CKG_DODF_NM") != "초급":
                continue
            if row.get("CKG_TIME_NM") not in ("15분이내", "30분이내"):
                continue

            name = row.get("CKG_NM", "").strip()
            if not name or name in seen_names:
                continue

            ingredients_raw = row.get("CKG_MTRL_CN", "")
            if any(kw in ingredients_raw for kw in EXCLUDE_KEYWORDS):
                continue

            seen_names.add(name)
            candidates.append({
                "_score": score(row),
                "name": name,
                "kind": row.get("CKG_KND_ACTO_NM", "").strip(),
                "time": row.get("CKG_TIME_NM", "").strip(),
                "difficulty": "초급",
                "servings": "1인분",
                "ingredients": parse_ingredients(ingredients_raw),
            })

    candidates.sort(key=lambda r: r["_score"], reverse=True)
    top = candidates[:TOP_N]

    # _score 필드 제거 후 id 부여
    result = []
    for i, item in enumerate(top, start=1):
        item.pop("_score")
        result.append({"id": i, **item})

    OUT_PATH.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"✓ {len(result)}개 후보 저장 → {OUT_PATH}")
    print(f"  파일 크기: {OUT_PATH.stat().st_size / 1024:.1f} KB")
    print()
    print("--- Step 2 Claude 프롬프트 ---")
    print("아래 JSON의 각 레시피에 자취생 친화적인 'steps' 배열(4~5단계)을 추가해줘.")
    print("나머지 필드는 그대로 유지하고, 완성된 JSON 배열만 출력해줘.")
    print()
    # 미리보기 (첫 3개 이름만)
    preview = [r["name"] for r in result[:3]]
    print(f"  후보 예시: {', '.join(preview)} ...")


if __name__ == "__main__":
    main()
