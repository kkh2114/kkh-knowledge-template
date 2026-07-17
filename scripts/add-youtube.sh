#!/usr/bin/env bash
# ============================================================
# add-youtube.sh — YouTube URL → inbox/*.md
#
# 사용:
#   ./scripts/add-youtube.sh "https://www.youtube.com/watch?v=XXX"
#   ./scripts/add-youtube.sh "https://youtu.be/XXX"
#
# 동작:
#   1) 메타데이터·설명·자막(ko 우선, en fallback) 다운로드
#   2) SRT 자막을 plain text 로 변환
#   3) 통합 .md 파일 1개를 inbox/ 에 저장 (편집 가능 staging)
#
# 의존: yt-dlp (brew install yt-dlp), python3
# 참조: AGENTS.md §13.1 (inbox 투입 → 다듬기 → raw 이전 → /compile)
# ============================================================

set -euo pipefail

# --- 1. 인자 검증 ---
URL="${1:-}"
if [[ -z "$URL" ]]; then
  cat <<'EOF' >&2
사용법: ./scripts/add-youtube.sh "<YouTube URL>"

예시:
  ./scripts/add-youtube.sh "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
  ./scripts/add-youtube.sh "https://youtu.be/dQw4w9WgXcQ"
EOF
  exit 1
fi

if ! [[ "$URL" =~ (youtube\.com/watch|youtu\.be/) ]]; then
  echo "❌ YouTube URL 형식이 아닙니다: $URL" >&2
  exit 1
fi

# --- 2. 프로젝트 경로 ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT"

# --- 3. yt-dlp 찾기 (프로젝트 .venv 우선) ---
YTDLP=""
if [[ -x "$PROJECT_ROOT/.venv/bin/yt-dlp" ]]; then
  YTDLP="$PROJECT_ROOT/.venv/bin/yt-dlp"
elif command -v yt-dlp >/dev/null 2>&1; then
  YTDLP="$(command -v yt-dlp)"
else
  cat <<'EOF' >&2
❌ yt-dlp 가 설치되어 있지 않습니다.
   설치 방법 중 하나:
     1) pip:  .venv/bin/pip install yt-dlp
     2) brew: brew install yt-dlp
EOF
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "❌ python3 필요" >&2
  exit 1
fi

# --- SSL 인증서 번들 (Python venv 대비) ---
# Python 3.14 venv 는 시스템 CA 번들을 자동 인식 못함 → certifi 사용
if [[ -x "$PROJECT_ROOT/.venv/bin/python" ]]; then
  CERT_PATH="$("$PROJECT_ROOT/.venv/bin/python" -c 'import certifi;print(certifi.where())' 2>/dev/null || true)"
  if [[ -n "$CERT_PATH" && -f "$CERT_PATH" ]]; then
    export SSL_CERT_FILE="$CERT_PATH"
    export REQUESTS_CA_BUNDLE="$CERT_PATH"
  fi
fi

if [[ -f "$PROJECT_ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$PROJECT_ROOT/.env"
  set +a
fi

KKH_INBOX="${KKH_INBOX:-$PROJECT_ROOT/inbox}"
INBOX="$KKH_INBOX"
mkdir -p "$INBOX"

# --- 4. 임시 디렉토리 ---
TMP="$(mktemp -d -t kkh-yt-XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

# --- 5. 메타데이터 ---
echo "📡 메타데이터 조회..."
if ! "$YTDLP" --dump-json --no-warnings "$URL" > "$TMP/info.json" 2>"$TMP/info.err"; then
  echo "❌ 영상 정보 조회 실패. yt-dlp 메시지:" >&2
  cat "$TMP/info.err" >&2
  exit 1
fi

# Python 인터프리터 결정 (이후 모든 단계에서 공통 사용)
PY="$PROJECT_ROOT/.venv/bin/python"
[[ -x "$PY" ]] || PY=python3

# video_id 를 bash 변수로 추출 (youtube_transcript.py 호출에 필요)
VIDEO_ID=$("$PY" -c "import json; d=json.load(open('$TMP/info.json')); print(d.get('id',''))" 2>/dev/null || echo "")

# --- 6. 자막 추출 (3단계 Fallback) ---
echo "📥 자막 추출 시도..."
TRANSCRIPT_TXT="$TMP/transcript.txt"
TRANSCRIPT_SRC="$TMP/transcript_source.txt"

# 1·2단계: youtube_transcript.py (youtube-transcript-api → Gemini API)
if [[ -n "$VIDEO_ID" ]] && \
   "$PY" "$SCRIPT_DIR/youtube_transcript.py" "$VIDEO_ID" "ko" \
     > "$TRANSCRIPT_TXT" 2>"$TMP/transcript.err"; then
  # 성공: 소스 정보 저장
  grep 'source=' "$TMP/transcript.err" | head -1 | sed 's/.*source=//' > "$TRANSCRIPT_SRC"
  echo "✅ 자막 추출 성공: $(cat "$TRANSCRIPT_SRC")"
else
  # 실패: stderr 출력 후 yt-dlp SRT fallback
  grep -v '^\[transcript\]' "$TMP/transcript.err" 2>/dev/null | head -5 >&2 || true
  echo "⚠️  youtube_transcript.py 실패 — yt-dlp SRT fallback 시도..."
  "$YTDLP" \
    --write-subs --write-auto-subs \
    --sub-langs "ko,en" \
    --skip-download \
    --convert-subs srt \
    --no-warnings \
    -o "$TMP/%(id)s.%(ext)s" \
    "$URL" > "$TMP/dl.log" 2>&1 || true
  echo "yt-dlp-srt" > "$TRANSCRIPT_SRC"
  touch "$TRANSCRIPT_TXT"   # 빈 파일 (Python 블록에서 SRT 스캔)
fi

# --- 7. Python 으로 md 파일 조립 ---

OUT_PATH=$("$PY" - "$TMP" "$INBOX" "$URL" <<'PYEOF'
import json, re, sys
from pathlib import Path
from datetime import date

tmp = Path(sys.argv[1])
inbox = Path(sys.argv[2])
url = sys.argv[3]
# bash 에서 넘겨준 transcript 파일 경로
transcript_txt = tmp / "transcript.txt"
transcript_src = tmp / "transcript_source.txt"

info = json.loads((tmp / "info.json").read_text())
title = info.get("title") or "(제목 없음)"
video_id = info.get("id") or ""
uploader = info.get("uploader") or ""
channel_id = info.get("channel_id") or ""
upload_date = info.get("upload_date") or ""   # YYYYMMDD
duration = info.get("duration") or 0
view_count = info.get("view_count") or 0
description = info.get("description") or ""

today = date.today().isoformat()
if len(upload_date) == 8:
    source_date = f"{upload_date[:4]}-{upload_date[4:6]}-{upload_date[6:]}"
    filename_date = upload_date
else:
    source_date = today
    filename_date = today.replace("-", "")

# 슬러그: 한글+영문+숫자 유지, 나머지 -
slug = re.sub(r'[^가-힣A-Za-z0-9]+', '-', title)
slug = re.sub(r'-+', '-', slug).strip('-').lower()[:60]
if not slug:
    slug = "untitled"

out_path = inbox / f"{filename_date}-youtube-{slug}.md"

# ── 자막 읽기 (3단계 fallback 결과 우선, 없으면 SRT 스캔) ──
sub_content = ""
sub_lang = "none"
sub_source = "none"

# 1·2단계 결과 확인
if transcript_txt.exists() and transcript_txt.stat().st_size > 0:
    raw_text = transcript_txt.read_text(errors="replace").strip()
    if raw_text:
        sub_content = raw_text
        raw_src = transcript_src.read_text().strip() if transcript_src.exists() else "unknown"
        if "gemini" in raw_src:
            sub_lang = "ko"
            sub_source = "gemini-api"
        elif "youtube-transcript-api" in raw_src:
            m = re.search(r"lang=(\S+)", raw_src)
            sub_lang = m.group(1) if m else "ko"
            sub_source = "youtube-transcript-api"
        else:
            sub_lang = "ko"
            sub_source = raw_src.strip() or "unknown"

# 외부 결과 없으면 yt-dlp SRT 스캔 (3단계)
if not sub_content:
    for lang_try in ("ko", "ko-auto", "en", "en-auto"):
        candidates = [
            tmp / f"{video_id}.{lang_try}.srt",
            tmp / f"{video_id}.{lang_try}-orig.srt",
        ]
        for p in candidates:
            if p.exists():
                lines, seen = [], set()
                for line in p.read_text(errors="replace").splitlines():
                    line = line.strip()
                    if not line or line.isdigit() or "-->" in line:
                        continue
                    line = re.sub(r"<[^>]+>", "", line)
                    if line and line not in seen:
                        seen.add(line)
                        lines.append(line)
                sub_content = "\n".join(lines)
                sub_lang = lang_try.split("-")[0]
                sub_source = "auto" if "-auto" in lang_try else "manual"
                break
        if sub_content:
            break

def yq(s):
    s = str(s) if s is not None else ""
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ")
    return f'"{s}"'

if duration:
    mins, secs = divmod(int(duration), 60)
else:
    mins = secs = 0

duration_label = f"{mins}분 {secs}초" if (mins or secs) else ""

md = [
    "---",
    f"title: {yq(title)}",
    f"url: {yq(url)}",
    f"source_date: {source_date}",
    f"ingested_at: {today}",
    "original_format: youtube",
    "category: 유튜브",
    f"channel: {yq(uploader)}",
    f"channel_id: {yq(channel_id)}",
    f"video_id: {yq(video_id)}",
    f"upload_date: {source_date}",
]
if duration_label:
    md.append(f"duration: {yq(duration_label)}")
if duration:
    md.append(f"duration_sec: {int(duration)}")
if view_count:
    md.append(f"view_count: {int(view_count)}")
md += [
    f"subtitle_lang: {sub_lang}",
    f"subtitle_source: {sub_source}",
    "---",
    "",
    f"# {title}",
    "",
    "## 메타데이터",
    f"- **채널:** {uploader}",
    f"- **업로드:** {source_date}",
]
if duration:
    md.append(f"- **길이:** {mins}분 {secs}초")
if view_count:
    md.append(f"- **조회:** {view_count:,}회")
md += [
    f"- **자막:** {sub_lang} ({sub_source})",
    f"- **URL:** <{url}>",
    "",
    "## 영상 설명",
    "",
    description if description else "(설명 없음)",
    "",
    "## 자막 (전문)",
    "",
    sub_content if sub_content else "(자막 없음)",
    "",
]

out_path.write_text("\n".join(md))
print(str(out_path))
PYEOF
)

# --- 8. 완료 보고 ---
SIZE=$(du -h "$OUT_PATH" | cut -f1)
BASENAME=$(basename "$OUT_PATH")

echo ""
echo "============================================================"
echo "✅ YouTube 영상 inbox 추가 완료"
echo "============================================================"
printf " 파일 : %s\n" "$BASENAME"
printf " 크기 : %s\n" "$SIZE"
printf " 경로 : %s\n" "$OUT_PATH"
echo "============================================================"
echo ""
echo " 다음 단계: /compile 실행하여 wiki 로 컴파일"
echo ""

osascript -e "display notification \"$BASENAME\" with title \"KKH-Knowledge: YouTube 추가\" sound name \"Tink\"" 2>/dev/null || true
