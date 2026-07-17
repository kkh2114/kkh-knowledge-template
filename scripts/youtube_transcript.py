#!/usr/bin/env python3
"""
youtube_transcript.py — YouTube 자막 3단계 Fallback 추출기

사용:
    python3 scripts/youtube_transcript.py <video_id> [ko|en]

출력:
    stdout — 자막 전문 텍스트
    stderr — 진행 로그 및 오류 메시지

종료코드:
    0 = 성공 (1단계 또는 2단계)
    1 = 모든 방법 실패 (yt-dlp SRT fallback으로 진행)
"""

import sys
import os
import re

if len(sys.argv) < 2:
    print("사용: youtube_transcript.py <video_id> [ko|en]", file=sys.stderr)
    sys.exit(1)

video_id = sys.argv[1]
lang = sys.argv[2] if len(sys.argv) > 2 else "ko"


def log(msg: str) -> None:
    print(msg, file=sys.stderr)


# ── 1단계: youtube-transcript-api ────────────────────────────────────────────
log(f"[1단계] youtube-transcript-api 시도 (video_id={video_id}, lang={lang})")
try:
    from youtube_transcript_api import (
        YouTubeTranscriptApi,
        NoTranscriptFound,
        TranscriptsDisabled,
        VideoUnavailable,
    )

    api = YouTubeTranscriptApi()
    languages = [lang, f"{lang}-KR", "en", "en-US"]

    try:
        snippet_list = api.fetch(video_id, languages=languages)
        segments = list(snippet_list)

        def _seg_text(seg) -> str:
            # v1.2.x: FetchedTranscriptSnippet 객체 (속성 접근)
            # v1.0.x: dict (키 접근)
            if hasattr(seg, "text"):
                return seg.text or ""
            return seg.get("text", "") if hasattr(seg, "get") else str(seg)

        text = " ".join(
            re.sub(r"\s+", " ", _seg_text(seg).strip())
            for seg in segments
            if _seg_text(seg).strip()
        )
        if text:
            print(text)
            log(f"[transcript] source=youtube-transcript-api lang={lang} segments={len(segments)}")
            sys.exit(0)
        else:
            log("[1단계] 자막 추출됐으나 내용 없음")
    except NoTranscriptFound:
        log(f"[1단계] NoTranscriptFound — 이 영상에 {lang}/en 자막 없음")
    except TranscriptsDisabled:
        log("[1단계] TranscriptsDisabled — 채널에서 자막 비활성화")
    except VideoUnavailable:
        log("[1단계] VideoUnavailable — 비공개 또는 삭제된 영상")

except ImportError:
    log("[1단계] youtube-transcript-api 미설치 — 건너뜀")
except Exception as e:
    log(f"[1단계] 예외: {type(e).__name__}: {e}")


# ── 2단계: Gemini API YouTube URL 직접 전사 ──────────────────────────────────
gemini_key = os.getenv("GEMINI_API_KEY", "").strip()
if not gemini_key:
    log("[2단계] GEMINI_API_KEY 없음 — 건너뜀 (.env 에 GEMINI_API_KEY 추가 시 활성화)")
else:
    log(f"[2단계] Gemini API 음성 전사 시도 (video_id={video_id})")
    try:
        from google import genai
        from google.genai import types

        client = genai.Client(api_key=gemini_key)
        yt_url = f"https://www.youtube.com/watch?v={video_id}"

        prompt = (
            "이 유튜브 영상의 내용을 한국어로 빠짐없이 전사해줘. "
            "말하는 내용을 그대로 옮겨적되, 타임스탬프는 필요 없어. "
            "영상이 한국어가 아니면 한국어로 번역해서 전사해줘."
        )

        # 최신 모델부터 시도 (모델 가용성은 API 키 등급에 따라 다름)
        GEMINI_MODELS = [
            "gemini-2.5-flash",
            "gemini-2.5-pro",
            "gemini-1.5-flash",
            "gemini-1.5-pro",
        ]
        response = None
        last_err = None
        for model_name in GEMINI_MODELS:
            try:
                response = client.models.generate_content(
                    model=model_name,
                    contents=types.Content(
                        parts=[
                            types.Part(file_data=types.FileData(file_uri=yt_url)),
                            types.Part(text=prompt),
                        ]
                    ),
                )
                log(f"[2단계] 사용 모델: {model_name}")
                break
            except Exception as model_err:
                log(f"[2단계] {model_name} 실패: {model_err}")
                last_err = model_err
                continue
        if response is None:
            raise last_err

        text = response.text.strip() if response.text else ""
        if text:
            print(text)
            log("[transcript] source=gemini-api")
            sys.exit(0)
        else:
            log("[2단계] Gemini 응답이 비어있음")

    except ImportError:
        log("[2단계] google-genai 미설치 — 건너뜀")
    except Exception as e:
        log(f"[2단계] 예외: {type(e).__name__}: {e}")


# ── 실패 ─────────────────────────────────────────────────────────────────────
log("[transcript] 1·2단계 모두 실패 — yt-dlp SRT fallback 사용")
sys.exit(1)
