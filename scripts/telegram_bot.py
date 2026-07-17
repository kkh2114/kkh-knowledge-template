#!/usr/bin/env python3
"""
KKH-Knowledge Telegram Bot
모바일 Telegram → inbox/ 자동 수집 파이프라인 (편집 가능 staging)

동작:
  텍스트    → YYYYMMDD-telegram-<slug>.md
  URL(웹)   → trafilatura 추출 → YYYYMMDD-link-<slug>.md
  URL(YouTube) → yt-dlp 메타데이터 → YYYYMMDD-youtube-<slug>.md
  사진      → 이미지 파일 + YYYYMMDD-photo-<slug>.md
  파일/문서  → 원본 파일 + YYYYMMDD-file-<slug>.md

필요 환경변수 (.env):
  TELEGRAM_BOT_TOKEN      @BotFather 에서 발급
  TELEGRAM_ALLOWED_USERS  쉼표 구분 user_id (빈값=전체 허용, 보안상 반드시 설정 권장)
  GITHUB_TOKEN            Fine-grained PAT (Contents: Write)
  GITHUB_REPO             "owner/repo" 형식
  GITHUB_BRANCH           기본값 main

실행 모드:
  WEBHOOK_URL 환경변수 있음 → webhook 모드 (Render/Railway 배포용)
  없음 → polling 모드 (로컬 개발·테스트)
"""

import base64
import hashlib
import os
import re
import unicodedata
from datetime import datetime, timezone
from pathlib import Path
from textwrap import dedent

import requests
from telegram import Update
from telegram.ext import (
    Application,
    CommandHandler,
    ContextTypes,
    MessageHandler,
    filters,
)

# ── Config ────────────────────────────────────────────────────────────────────

BOT_TOKEN = os.environ["TELEGRAM_BOT_TOKEN"]
ALLOWED_USERS: set[int] = {
    int(uid.strip())
    for uid in os.environ.get("TELEGRAM_ALLOWED_USERS", "").split(",")
    if uid.strip().isdigit()
}
GITHUB_TOKEN = os.environ["GITHUB_TOKEN"]
GITHUB_REPO = os.environ["GITHUB_REPO"]   # "owner/repo"
GITHUB_BRANCH = os.environ.get("GITHUB_BRANCH", "main")
INBOX_PATH = "inbox"

YOUTUBE_RE = re.compile(
    r"https?://(?:www\.)?(?:youtube\.com/watch\?[^\s]*v=|youtu\.be/)[\w\-]+"
)
URL_RE = re.compile(r"https?://[^\s]+")

# ── Utilities ─────────────────────────────────────────────────────────────────

def slugify(text: str, max_len: int = 50) -> str:
    text = unicodedata.normalize("NFC", text)
    text = re.sub(r"[^\w\s가-힣a-zA-Z0-9]", "", text)
    text = re.sub(r"[\s_]+", "-", text.strip())
    return text[:max_len].strip("-").lower() or "untitled"


def today() -> str:
    return datetime.now(timezone.utc).strftime("%Y%m%d")


def now_iso() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%d")


def safe_title(text: str) -> str:
    return text.replace('"', "'")

# ── GitHub API ────────────────────────────────────────────────────────────────

def github_commit(path: str, content: bytes, message: str) -> bool:
    url = f"https://api.github.com/repos/{GITHUB_REPO}/contents/{path}"
    headers = {
        "Authorization": f"token {GITHUB_TOKEN}",
        "Accept": "application/vnd.github.v3+json",
    }
    r = requests.get(url, headers=headers, params={"ref": GITHUB_BRANCH}, timeout=10)
    sha = r.json().get("sha") if r.status_code == 200 else None

    payload: dict = {
        "message": message,
        "content": base64.b64encode(content).decode(),
        "branch": GITHUB_BRANCH,
    }
    if sha:
        payload["sha"] = sha

    r = requests.put(url, headers=headers, json=payload, timeout=15)
    return r.status_code in (200, 201)

# ── Note builders ─────────────────────────────────────────────────────────────

def make_text_note(text: str) -> tuple[str, str]:
    slug = slugify(text[:40])
    filename = f"{today()}-telegram-{slug}.md"
    content = dedent(f"""\
        ---
        title: "{safe_title(text[:60])}"
        source: human-authored
        domain: inbox
        tags: [telegram, 메모]
        created: {now_iso()}
        updated: {now_iso()}
        original_format: telegram-text
        ---

        # 메모

        {text}
        """)
    return filename, content


def make_web_note(url: str, context: str = "") -> tuple[str, str]:
    title = author = sitename = published = body = ""
    try:
        import trafilatura
        downloaded = trafilatura.fetch_url(url)
        if downloaded:
            meta = trafilatura.extract_metadata(downloaded)
            body = trafilatura.extract(downloaded) or ""
            if meta:
                title = (meta.title or "")[:60]
                author = meta.author or ""
                sitename = meta.sitename or ""
                published = str(meta.date) if meta.date else now_iso()
    except Exception:
        pass

    title = title or url[:60]
    published = published or now_iso()
    slug = slugify(title)
    filename = f"{today()}-link-{slug}.md"

    context_block = f"\n## 수집 메모\n\n{context}\n" if context else ""
    content = dedent(f"""\
        ---
        title: "{safe_title(title)}"
        source_url: "{url}"
        source_date: "{published}"
        ingested_at: "{now_iso()}"
        original_format: web
        web:
          title: "{safe_title(title)}"
          author: "{author}"
          sitename: "{sitename}"
          published: "{published}"
        ---

        ## 메타데이터

        - 사이트: {sitename}
        - 저자: {author}
        - 발행일: {published}
        - URL: {url}
        {context_block}
        ## 본문

        {body or "(본문 추출 실패 — 원본 URL 참조)"}
        """)
    return filename, content


def make_youtube_note(url: str, context: str = "") -> tuple[str, str]:
    title = channel = upload_date = video_id = description = ""
    duration = view_count = 0
    try:
        import yt_dlp
        with yt_dlp.YoutubeDL({"quiet": True, "no_warnings": True, "skip_download": True}) as ydl:
            info = ydl.extract_info(url, download=False)
        title = (info.get("title") or "")[:60]
        channel = info.get("uploader") or info.get("channel") or ""
        raw_date = info.get("upload_date", "")
        upload_date = f"{raw_date[:4]}-{raw_date[4:6]}-{raw_date[6:]}" if len(raw_date) == 8 else now_iso()
        duration = info.get("duration", 0) or 0
        view_count = info.get("view_count", 0) or 0
        video_id = info.get("id", "")
        description = (info.get("description") or "")[:500]
    except Exception:
        pass

    title = title or "YouTube 영상"
    upload_date = upload_date or now_iso()
    slug = slugify(title)
    filename = f"{today()}-youtube-{slug}.md"

    context_block = f"\n## 수집 메모\n\n{context}\n" if context else ""
    content = dedent(f"""\
        ---
        title: "{safe_title(title)}"
        source_url: "{url}"
        source_date: "{upload_date}"
        ingested_at: "{now_iso()}"
        original_format: youtube
        youtube:
          title: "{safe_title(title)}"
          channel: "{channel}"
          video_id: "{video_id}"
          upload_date: "{upload_date}"
          duration_sec: {duration}
          view_count: {view_count}
        ---

        ## 메타데이터

        - 채널: {channel}
        - 업로드: {upload_date}
        - 시간: {duration // 60}분 {duration % 60}초
        - 조회수: {view_count:,}
        - URL: {url}
        {context_block}
        ## 설명

        {description or "(설명 없음)"}
        """)
    return filename, content


def make_photo_note(caption: str, img_filename: str) -> tuple[str, str]:
    slug = slugify(caption[:30] if caption else "photo")
    note_filename = f"{today()}-photo-{slug}.md"
    content = dedent(f"""\
        ---
        title: "사진: {safe_title((caption or '(캡션 없음)')[:50])}"
        source: human-authored
        domain: inbox
        tags: [telegram, 사진]
        created: {now_iso()}
        updated: {now_iso()}
        original_format: telegram-photo
        ---

        ## 사진

        ![[{img_filename}]]

        ## 캡션

        {caption or "(캡션 없음)"}
        """)
    return note_filename, content


def make_file_note(orig_name: str, save_name: str, caption: str) -> tuple[str, str]:
    slug = slugify(Path(orig_name).stem)
    note_name = f"{today()}-file-{slug}.md"
    content = dedent(f"""\
        ---
        title: "파일: {safe_title(orig_name[:50])}"
        source: human-authored
        domain: inbox
        tags: [telegram, 파일]
        created: {now_iso()}
        updated: {now_iso()}
        original_format: telegram-file
        ---

        ## 파일

        첨부: `{save_name}`

        ## 캡션

        {caption or "(캡션 없음)"}
        """)
    return note_name, content

# ── Auth ──────────────────────────────────────────────────────────────────────

def is_allowed(user_id: int) -> bool:
    return not ALLOWED_USERS or user_id in ALLOWED_USERS

# ── Telegram handlers ─────────────────────────────────────────────────────────

async def cmd_start(update: Update, ctx: ContextTypes.DEFAULT_TYPE) -> None:
    if not is_allowed(update.effective_user.id):
        await update.message.reply_text("접근 권한 없음.")
        return
    await update.message.reply_text(
        "KKH-Knowledge 수집봇 🗂️\n\n"
        "텍스트·URL·사진·파일을 보내면 inbox/ 에 저장합니다 (편집 가능).\n\n"
        f"내 Telegram user_id: `{update.effective_user.id}`",
        parse_mode="Markdown",
    )


async def handle_text(update: Update, ctx: ContextTypes.DEFAULT_TYPE) -> None:
    if not is_allowed(update.effective_user.id):
        return
    text = update.message.text or ""
    urls = URL_RE.findall(text)

    if not urls:
        filename, content = make_text_note(text)
        ok = github_commit(f"{INBOX_PATH}/{filename}", content.encode(), f"bot: telegram 메모 {filename}")
        await update.message.reply_text(
            f"{'✅' if ok else '❌'} 저장: `{filename}`", parse_mode="Markdown"
        )
        return

    url = urls[0]
    context = URL_RE.sub("", text).strip()

    if YOUTUBE_RE.search(url):
        await update.message.reply_text("📹 YouTube 메타데이터 추출 중...")
        filename, content = make_youtube_note(url, context)
    else:
        await update.message.reply_text("🔗 링크 본문 추출 중...")
        filename, content = make_web_note(url, context)

    ok = github_commit(f"{INBOX_PATH}/{filename}", content.encode(), f"bot: {filename}")
    await update.message.reply_text(
        f"{'✅' if ok else '❌'} 저장: `{filename}`", parse_mode="Markdown"
    )


async def handle_photo(update: Update, ctx: ContextTypes.DEFAULT_TYPE) -> None:
    if not is_allowed(update.effective_user.id):
        return
    await update.message.reply_text("📷 사진 저장 중...")
    photo = update.message.photo[-1]
    caption = update.message.caption or ""
    tg_file = await ctx.bot.get_file(photo.file_id)
    img_bytes = await tg_file.download_as_bytearray()

    slug = slugify(caption[:30] if caption else "photo")
    img_filename = f"{today()}-photo-{slug or photo.file_id[:8]}.jpg"
    note_filename, note_content = make_photo_note(caption, img_filename)

    ok1 = github_commit(f"{INBOX_PATH}/{img_filename}", bytes(img_bytes), f"bot: 사진 {img_filename}")
    ok2 = github_commit(f"{INBOX_PATH}/{note_filename}", note_content.encode(), f"bot: 사진 메모 {note_filename}")
    await update.message.reply_text(
        f"{'✅' if ok1 and ok2 else '⚠️'} 저장: `{note_filename}`", parse_mode="Markdown"
    )


async def handle_document(update: Update, ctx: ContextTypes.DEFAULT_TYPE) -> None:
    if not is_allowed(update.effective_user.id):
        return
    doc = update.message.document
    caption = update.message.caption or ""
    await update.message.reply_text(f"📎 파일 저장 중: {doc.file_name}")
    tg_file = await ctx.bot.get_file(doc.file_id)
    file_bytes = await tg_file.download_as_bytearray()

    orig_name = doc.file_name or "document"
    ext = Path(orig_name).suffix
    slug = slugify(Path(orig_name).stem)
    save_name = f"{today()}-file-{slug}{ext}"
    note_name, note_content = make_file_note(orig_name, save_name, caption)

    ok1 = github_commit(f"{INBOX_PATH}/{save_name}", bytes(file_bytes), f"bot: 파일 {save_name}")
    ok2 = github_commit(f"{INBOX_PATH}/{note_name}", note_content.encode(), f"bot: 파일 메모 {note_name}")
    await update.message.reply_text(
        f"{'✅' if ok1 and ok2 else '⚠️'} 저장: `{save_name}`", parse_mode="Markdown"
    )

# ── Entry point ───────────────────────────────────────────────────────────────

def main() -> None:
    app = Application.builder().token(BOT_TOKEN).build()
    app.add_handler(CommandHandler("start", cmd_start))
    app.add_handler(CommandHandler("help", cmd_start))
    app.add_handler(MessageHandler(filters.TEXT & ~filters.COMMAND, handle_text))
    app.add_handler(MessageHandler(filters.PHOTO, handle_photo))
    app.add_handler(MessageHandler(filters.Document.ALL, handle_document))

    webhook_url = os.environ.get("WEBHOOK_URL")
    if webhook_url:
        port = int(os.environ.get("PORT", 8080))
        print(f"Webhook mode — port {port}, url {webhook_url}")
        app.run_webhook(listen="0.0.0.0", port=port, webhook_url=webhook_url)
    else:
        print("Polling mode (로컬 테스트)")
        app.run_polling()


if __name__ == "__main__":
    main()
