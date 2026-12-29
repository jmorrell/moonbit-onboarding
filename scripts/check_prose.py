#!/usr/bin/env python3
"""Audit Markdown files in next/ for STE sentence-length limits and banned LLM clichés."""

from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent / "next"

BANNED_PHRASES = [
    "delve",
    "unlock",
    "seamless",
    "seamlessly",
    "powerful",
    "modern",
    "robust",
    "leverage",
    "ecosystem",
    "let's dive in",
    "in this section, we will",
    "under the hood",
    "at the end of the day",
    "it's worth noting",
    "without further ado",
    "straightforward",
    "crucial",
    "essential",
    "game-changer",
    "comprehensive",
    "first-class citizen",
    "congratulations",
    "you have successfully",
    "simply",
    "effortlessly",
    "elegantly",
    "dive into",
    "harness",
    "empower",
    "streamline",
    "notably",
    "importantly",
    "in summary",
    "to summarize",
    "game changer",
    "first-class",
]

HARD_CEILING = 25
TARGET_MAX = 20


def strip_markdown_blocks(text: str) -> list[tuple[int, str]]:
    """Return prose lines (line_num, line) excluding fenced blocks, directives, tables, headings."""
    lines = text.splitlines()
    prose: list[tuple[int, str]] = []
    fence_char: str | None = None
    fence_len = 0

    for idx, line in enumerate(lines, start=1):
        stripped = line.strip()
        # Handle fenced code / directive blocks (``` or ~~~)
        m = re.match(r"^(`{3,}|~{3,})", stripped)
        if m:
            tok = m.group(1)
            if fence_char is None:
                fence_char = tok[0]
                fence_len = len(tok)
            elif tok[0] == fence_char and len(tok) >= fence_len and stripped == tok:
                fence_char = None
                fence_len = 0
            continue
        if fence_char is not None:
            continue
        if not stripped:
            prose.append((idx, ""))
            continue
        # Skip headings and table rows
        if stripped.startswith("#") or stripped.startswith("|"):
            prose.append((idx, ""))
            continue
        prose.append((idx, stripped))
    return prose


def clean_inline_markdown(s: str) -> str:
    # Replace markdown links [text](url) with text
    s = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", s)
    # Replace inline code `...` with placeholder tokens (keep 1 word per inline code span)
    s = re.sub(r"`[^`]+`", "CODE", s)
    # Strip bold/italic markers
    s = s.replace("**", "").replace("*", "")
    return s


def extract_sentences(prose_lines: list[tuple[int, str]]) -> list[tuple[int, str]]:
    """Split prose paragraphs and list items into individual sentences."""
    items: list[tuple[int, str]] = []
    buf_line = 0
    buf_parts: list[str] = []

    def flush():
        nonlocal buf_line, buf_parts
        if buf_parts:
            items.append((buf_line, " ".join(buf_parts)))
            buf_parts = []
            buf_line = 0

    for lineno, line in prose_lines:
        if not line:
            flush()
            continue
        # Treat each list item as a separate unit
        list_m = re.match(r"^(?:[-*]|\d+\.)\s+(.*)$", line)
        if list_m:
            flush()
            buf_line = lineno
            buf_parts = [list_m.group(1)]
            continue
        if not buf_parts:
            buf_line = lineno
        buf_parts.append(line)
    flush()

    sentences: list[tuple[int, str]] = []
    for lineno, block in items:
        cleaned = clean_inline_markdown(block)
        # Protect abbreviations like Node.js, e.g., i.e., v1.0
        protected = re.sub(r"\b(Node|e\.g|i\.e|v\d+)\.", r"\1<DOT>", cleaned)
        protected = re.sub(r"(\d)\.(\d)", r"\1<DOT>\2", protected)
        for part in re.split(r"(?<=[.!?])\s+", protected):
            sent = part.replace("<DOT>", ".").strip()
            if sent:
                sentences.append((lineno, sent))
    return sentences


def count_words(sentence: str) -> int:
    tokens = re.findall(r"[A-Za-z0-9_'-]+", sentence)
    return len(tokens)


def main() -> int:
    md_files = sorted(
        p for p in ROOT.rglob("*.md") if "sources" not in p.parts and "_build" not in p.parts
    )
    errors = 0
    warnings = 0

    for path in md_files:
        rel = path.relative_to(ROOT.parent)
        raw = path.read_text(encoding="utf-8")
        prose_lines = strip_markdown_blocks(raw)

        # Check banned clichés and em-dashes across all non-fenced text (including headings & tables)
        non_code_lines = []
        fence_char = None
        fence_len = 0
        for line in raw.splitlines():
            st = line.strip()
            m = re.match(r"^(`{3,}|~{3,})", st)
            if m:
                tok = m.group(1)
                if fence_char is None:
                    fence_char, fence_len = tok[0], len(tok)
                elif tok[0] == fence_char and len(tok) >= fence_len and st == tok:
                    fence_char, fence_len = None, 0
                continue
            if fence_char is None:
                non_code_lines.append(line)
        lower_raw = "\n".join(non_code_lines).lower()
        for phrase in BANNED_PHRASES:
            pattern = r"\b" + re.escape(phrase) + r"\b"
            if re.search(pattern, lower_raw):
                print(f"[CLICHE] {rel}: found banned phrase '{phrase}'")
                errors += 1

        em_count = sum(line.count("—") for line in non_code_lines)
        if em_count > 0:
            print(f"[EM-DASH] {rel}: found {em_count} em-dash(es)")
            warnings += 1

        for lineno, sent in extract_sentences(prose_lines):
            wc = count_words(sent)
            if wc > HARD_CEILING:
                print(f"[TOO LONG {wc}w] {rel}:{lineno}: {sent}")
                errors += 1
            elif wc > TARGET_MAX:
                print(f"[LONG {wc}w] {rel}:{lineno}: {sent}")
                warnings += 1

    print(f"\nChecked {len(md_files)} files: {errors} error(s), {warnings} warning(s).")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
