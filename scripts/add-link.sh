#!/usr/bin/env bash
# ============================================================
# add-link.sh — 웹 링크(URL) → inbox/*.md
#
# 사용:
#   ./scripts/add-link.sh "https://example.com/articles/123"
#
# 동작:
#   1) trafilatura 로 본문 추출 (광고·메뉴·사이드바 제거)
#   2) 제목·저자·발행일 자동 감지
#   3) Markdown 변환 + frontmatter 조립
#   4) inbox/YYYYMMDD-link-<slug>.md 저장 (편집 가능 staging)
#
# 의존: python3 + trafilatura (requirements.txt 에 포함)
# 참조: AGENTS.md §6, §13.1 (inbox 투입 → 다듬기 → raw 이전 → /compile)
# ============================================================

set -euo pipefail

# --- 1. 인자 검증 ---
URL="${1:-}"
if [[ -z "$URL" ]]; then
  cat <<'EOF' >&2
사용법: ./scripts/add-link.sh "<URL>"

예시:
  ./scripts/add-link.sh "https://www.example.com/article"
  ./scripts/add-link.sh "https://blog.site.kr/post/123"

주의:
  - http:// 또는 https:// 로 시작해야 함
  - 로그인 필요 페이지, SPA(자바스크립트 렌더링) 일부는 추출 제한적
  - YouTube 는 add-youtube.sh 사용
EOF
  exit 1
fi

if ! [[ "$URL" =~ ^https?:// ]]; then
  echo "❌ http:// 또는 https:// 로 시작하는 URL 이어야 합니다: $URL" >&2
  exit 1
fi

if [[ "$URL" =~ (youtube\.com/watch|youtu\.be/) ]]; then
  echo "ℹ️  YouTube 링크는 add-youtube.sh 를 사용하세요." >&2
  echo "   ./scripts/add-youtube.sh \"$URL\"" >&2
  exit 1
fi

# --- 2. 프로젝트 경로 ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT"

if [[ -f "$PROJECT_ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$PROJECT_ROOT/.env"
  set +a
fi

KKH_INBOX="${KKH_INBOX:-$PROJECT_ROOT/inbox}"
INBOX="$KKH_INBOX"
mkdir -p "$INBOX"

# --- 3. Python + trafilatura 확인 ---
PY="$PROJECT_ROOT/.venv/bin/python"
if [[ ! -x "$PY" ]]; then
  echo "❌ .venv 없음. python3 -m venv .venv && .venv/bin/pip install -r requirements.txt" >&2
  exit 1
fi

if ! "$PY" -c 'import trafilatura' 2>/dev/null; then
  cat <<'EOF' >&2
❌ trafilatura 미설치.
   설치: .venv/bin/pip install -r requirements.txt
EOF
  exit 1
fi

# --- 4. SSL 인증서 번들 (Python venv 대비) ---
CERT_PATH="$("$PY" -c 'import certifi;print(certifi.where())' 2>/dev/null || true)"
if [[ -n "$CERT_PATH" && -f "$CERT_PATH" ]]; then
  export SSL_CERT_FILE="$CERT_PATH"
  export REQUESTS_CA_BUNDLE="$CERT_PATH"
fi

echo "📡 본문 추출 중... (수 초 소요)"

# --- 5. Python 으로 fetch + 추출 + md 파일 조립 ---
OUT_PATH=$("$PY" - "$INBOX" "$URL" <<'PYEOF'
import re, sys
from pathlib import Path
from datetime import date

try:
    import trafilatura
    from trafilatura.settings import use_config
except ImportError as e:
    print(f"ERR: trafilatura 임포트 실패: {e}", file=sys.stderr)
    sys.exit(2)

inbox = Path(sys.argv[1])
url = sys.argv[2]

# 다운로드 (User-Agent 등 기본 설정)
downloaded = trafilatura.fetch_url(url)
if not downloaded:
    print(f"ERR: URL 다운로드 실패 (네트워크·접근 제한·잘못된 URL): {url}", file=sys.stderr)
    sys.exit(3)

# 본문 추출 (Markdown 형식)
body_md = trafilatura.extract(
    downloaded,
    output_format="markdown",
    include_comments=False,
    include_tables=True,
    include_links=True,
    include_images=False,
    favor_precision=True,
) or ""

# 메타데이터 추출
meta = trafilatura.extract_metadata(downloaded)

title = (meta.title if meta else None) or "(제목 없음)"
author = (meta.author if meta else None) or ""
published = (meta.date if meta else None) or ""        # YYYY-MM-DD 형태 기대
sitename = (meta.sitename if meta else None) or ""
description = (meta.description if meta else None) or ""

# 필드 정규화
if published and len(published) >= 10 and re.match(r"^\d{4}-\d{2}-\d{2}", published):
    source_date = published[:10]
    filename_date = source_date.replace("-", "")
else:
    today = date.today().isoformat()
    source_date = today
    filename_date = today.replace("-", "")

today = date.today().isoformat()

# 슬러그: 한글+영문+숫자 유지
slug = re.sub(r"[^가-힣A-Za-z0-9]+", "-", title)
slug = re.sub(r"-+", "-", slug).strip("-").lower()[:60]
if not slug:
    slug = "untitled"

out_path = inbox / f"{filename_date}-link-{slug}.md"

def yq(s):
    s = str(s) if s is not None else ""
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ").strip()
    return f'"{s}"'

md = [
    "---",
    f"source_url: {yq(url)}",
    f"source_date: {source_date}",
    f"ingested_at: {today}",
    "original_format: web",
    "",
    "web:",
    f"  title: {yq(title)}",
]
if author:
    md.append(f"  author: {yq(author)}")
if sitename:
    md.append(f"  sitename: {yq(sitename)}")
if published:
    md.append(f"  published: {source_date}")
md += [
    "---",
    "",
    f"# {title}",
    "",
    "## 메타데이터",
]
if sitename:
    md.append(f"- **사이트:** {sitename}")
if author:
    md.append(f"- **작성자:** {author}")
md.append(f"- **발행일:** {source_date}")
md.append(f"- **URL:** <{url}>")
md.append("")
if description:
    md.append("## 요약 (원문 메타)")
    md.append("")
    md.append(description)
    md.append("")
md.append("## 본문")
md.append("")
md.append(body_md if body_md else "(본문 추출 실패 — 수동 복사 필요)")
md.append("")

out_path.write_text("\n".join(md))
print(str(out_path))
PYEOF
)

if [[ -z "$OUT_PATH" || ! -f "$OUT_PATH" ]]; then
  echo "❌ md 파일 생성 실패. Python 출력 확인." >&2
  exit 1
fi

# --- 6. 완료 보고 ---
SIZE=$(du -h "$OUT_PATH" | cut -f1)
BASENAME=$(basename "$OUT_PATH")
WORDS=$(wc -w < "$OUT_PATH" | tr -d ' ')

echo ""
echo "============================================================"
echo "✅ 웹 링크 inbox 추가 완료"
echo "============================================================"
printf " 파일 : %s\n" "$BASENAME"
printf " 크기 : %s (%s 단어)\n" "$SIZE" "$WORDS"
printf " 경로 : %s\n" "$OUT_PATH"
echo "============================================================"
echo ""
echo " 다음 단계: inbox/ 에서 내용 다듬은 뒤 → raw/ 로 이전 → /compile"
echo ""

osascript -e "display notification \"$BASENAME\" with title \"KKH-Knowledge: 웹 링크 추가\" sound name \"Tink\"" 2>/dev/null || true
