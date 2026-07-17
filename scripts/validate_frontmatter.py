#!/usr/bin/env python3
"""
validate_frontmatter.py — wiki/ 의 모든 .md 파일 frontmatter 검증

실행:
    .venv/bin/python scripts/validate_frontmatter.py
    .venv/bin/python scripts/validate_frontmatter.py wiki/business

요구: Python 3.11+
의존: python-frontmatter, pyyaml, click
참조: _prompts/validate-frontmatter.md / AGENTS.md §3
"""

from __future__ import annotations

import os
import re
import sys
from datetime import date, datetime
from pathlib import Path
from typing import Iterable

try:
    import click
    import frontmatter
except ImportError as e:
    sys.stderr.write(
        "필수 패키지 미설치. 다음 실행:\n"
        "  .venv/bin/pip install -r requirements.txt\n"
        f"\n원본 에러: {e}\n"
    )
    sys.exit(2)


REQUIRED_FIELDS = {"title", "source", "domain", "created", "updated"}
ALLOWED_SOURCE = {"llm-compiled", "human-authored", "mixed", "llm-synthesized"}
ALLOWED_DOMAIN = {"business", "personal"}
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")

SENSITIVE_PATTERNS = {
    "주민번호 패턴": re.compile(r"\b\d{6}-\d{7}\b"),
    "사업자번호 패턴": re.compile(r"\b\d{3}-\d{2}-\d{5}\b"),
    "API 키 패턴 (sk-)": re.compile(r"\bsk-[A-Za-z0-9]{20,}\b"),
}


def iter_markdown(root: Path) -> Iterable[Path]:
    for path in root.rglob("*.md"):
        if any(part.startswith(".") for part in path.parts):
            continue
        if path.name == "README.md":
            continue
        yield path


def as_date(value) -> date | None:
    if isinstance(value, date) and not isinstance(value, datetime):
        return value
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, str) and DATE_RE.match(value):
        try:
            return date.fromisoformat(value)
        except ValueError:
            return None
    return None


def check_file(path: Path, wiki_root: Path) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []

    try:
        post = frontmatter.load(path)
    except Exception as exc:  # frontmatter lib raises varied exceptions
        errors.append(f"frontmatter 파싱 실패: {exc}")
        return errors, warnings

    meta = post.metadata
    missing = REQUIRED_FIELDS - set(meta.keys())
    for field in missing:
        errors.append(f"필수 필드 누락: {field}")

    source = meta.get("source")
    if source is not None and source not in ALLOWED_SOURCE:
        errors.append(f"source 값 '{source}' 은 허용되지 않음 (허용: {sorted(ALLOWED_SOURCE)})")

    domain = meta.get("domain")
    if domain is not None and domain not in ALLOWED_DOMAIN:
        errors.append(f"domain 값 '{domain}' 은 허용되지 않음 (허용: {sorted(ALLOWED_DOMAIN)})")

    # 경로/도메인 일치
    if domain in ALLOWED_DOMAIN:
        try:
            rel_parts = path.relative_to(wiki_root).parts
            if rel_parts and rel_parts[0] in ALLOWED_DOMAIN and rel_parts[0] != domain:
                errors.append(
                    f"경로-도메인 불일치: 파일 경로 '{rel_parts[0]}/' 이지만 frontmatter domain='{domain}'"
                )
        except ValueError:
            pass

    created = as_date(meta.get("created"))
    updated = as_date(meta.get("updated"))
    if meta.get("created") is not None and created is None:
        errors.append("created 필드가 YYYY-MM-DD 형식이 아님")
    if meta.get("updated") is not None and updated is None:
        errors.append("updated 필드가 YYYY-MM-DD 형식이 아님")
    if created and updated and updated < created:
        errors.append(f"updated({updated}) < created({created})")

    # source별 규칙
    if source in {"llm-compiled", "mixed"}:
        raw_refs = meta.get("raw_refs")
        if not raw_refs:
            warnings.append("raw_refs 비어있음 (llm-compiled/mixed 인데 출처 불명)")

    # 합성 지식(llm-synthesized) 규칙: 근거 링크 필수, 검증 상태 명시, 격리 구역 권고
    if source == "llm-synthesized":
        if not meta.get("derived_from"):
            warnings.append("derived_from 비어있음 (llm-synthesized 는 근거 노트를 반드시 링크해야 함)")
        if "verified" not in meta:
            warnings.append("verified 필드 없음 (llm-synthesized 는 verified: true/false 명시 권장)")
        try:
            rel_parts = path.relative_to(wiki_root).parts
            if not (rel_parts and rel_parts[0] == "_synthesis"):
                warnings.append("llm-synthesized 페이지는 wiki/_synthesis/ 격리 구역 권장 (현재 위치 밖)")
        except ValueError:
            pass

    verified = meta.get("verified")
    if verified is not None and not isinstance(verified, bool):
        errors.append(f"verified 필드는 불리언(true/false)여야 함 (현재: {type(verified).__name__})")

    # 타입 검증
    for list_field in ("tags", "aliases", "raw_refs", "related", "derived_from"):
        value = meta.get(list_field)
        if value is not None and not isinstance(value, list):
            errors.append(f"{list_field} 필드는 리스트여야 함 (현재: {type(value).__name__})")

    compile_version = meta.get("compile_version")
    if compile_version is not None:
        if not isinstance(compile_version, int) or compile_version < 1:
            errors.append(f"compile_version 은 1 이상의 정수여야 함 (현재: {compile_version!r})")

    # 민감정보 스캔 (본문만, frontmatter 는 제외)
    content = post.content
    for name, pattern in SENSITIVE_PATTERNS.items():
        match = pattern.search(content)
        if match:
            line_no = content[: match.start()].count("\n") + 1
            warnings.append(f"민감정보 감지 ({name}) 라인 {line_no}")

    return errors, warnings


@click.command()
@click.argument("targets", nargs=-1, type=click.Path(exists=True, file_okay=False))
@click.option("--wiki-root", envvar="KKH_WIKI", default=None,
              help="wiki 루트 경로 (기본: $KKH_WIKI 또는 <project>/wiki)")
def main(targets: tuple[str, ...], wiki_root: str | None) -> None:
    """wiki 의 frontmatter 를 검증한다."""
    here = Path(__file__).resolve().parent.parent
    wiki = Path(wiki_root) if wiki_root else here / "wiki"

    if not wiki.exists():
        click.echo(f"❌ wiki 디렉토리가 없음: {wiki}", err=True)
        sys.exit(2)

    paths: list[Path]
    if targets:
        paths = []
        for t in targets:
            p = Path(t).resolve()
            if p.is_file():
                paths.append(p)
            else:
                paths.extend(iter_markdown(p))
    else:
        paths = list(iter_markdown(wiki))

    total = len(paths)
    failed = 0
    warned = 0
    passed = 0

    report_errors: list[tuple[Path, list[str]]] = []
    report_warnings: list[tuple[Path, list[str]]] = []

    for path in paths:
        errors, warnings = check_file(path, wiki_root=wiki)
        if errors:
            failed += 1
            report_errors.append((path, errors))
        else:
            passed += 1
        if warnings:
            warned += 1
            report_warnings.append((path, warnings))

    click.echo("=" * 60)
    click.echo("Frontmatter Validation Report")
    click.echo("=" * 60)
    click.echo(f"검사 대상: {total}")
    click.echo(f"통과     : {passed}")
    click.echo(f"실패     : {failed}")
    click.echo(f"경고 동반: {warned}")
    click.echo("")

    if report_errors:
        click.secho("[ERRORS]", fg="red", bold=True)
        for path, errs in report_errors:
            rel = path.relative_to(here)
            click.echo(f"- {rel}")
            for e in errs:
                click.echo(f"    • {e}")
        click.echo("")

    if report_warnings:
        click.secho("[WARNINGS]", fg="yellow", bold=True)
        for path, warns in report_warnings:
            rel = path.relative_to(here)
            click.echo(f"- {rel}")
            for w in warns:
                click.echo(f"    • {w}")
        click.echo("")

    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
