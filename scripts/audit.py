#!/usr/bin/env python3
"""Static hygiene and checksum audit for erdos-738-lean."""

from __future__ import annotations

import hashlib
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LEAN_FILES = [ROOT / "Targets.lean", ROOT / "Erdos738Bridge.lean"]
FORBIDDEN_RE = re.compile(
    r"\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern|csimp|set_option)\b"
)
HOST_PATH_RE = re.compile(r"(/Users/|/home/|[A-Za-z]:\\\\)")


def strip_lean_comments(text: str) -> str:
    out: list[str] = []
    i, n, depth = 0, len(text), 0
    while i < n:
        if depth == 0 and text[i : i + 2] == "--":
            while i < n and text[i] != "\n":
                i += 1
        elif text[i : i + 2] == "/-":
            depth += 1
            i += 2
        elif depth > 0 and text[i : i + 2] == "-/":
            depth -= 1
            i += 2
        elif depth == 0:
            out.append(text[i])
            i += 1
        else:
            if text[i] == "\n":
                out.append("\n")
            i += 1
    return "".join(out)


def sha256_file(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    errors: list[str] = []

    for lf in LEAN_FILES:
        rel = lf.relative_to(ROOT)
        code = strip_lean_comments(lf.read_text(encoding="utf-8"))
        for lineno, line in enumerate(code.splitlines(), 1):
            m = FORBIDDEN_RE.search(line)
            if m:
                errors.append(f"forbidden token {m.group(1)!r} at {rel}:{lineno}")

    for p in sorted(ROOT.rglob("*")):
        if not p.is_file():
            continue
        parts = p.relative_to(ROOT).parts
        if parts[0] in {".git", ".lake", "build"}:
            continue
        if p.name in {"audit.py", ".DS_Store"}:
            continue
        try:
            content = p.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        if HOST_PATH_RE.search(content):
            errors.append(f"host-local path found in {p.relative_to(ROOT)}")

    sums_file = ROOT / "SHA256SUMS.txt"
    checked = 0
    if sums_file.exists():
        for lineno, raw in enumerate(sums_file.read_text(encoding="utf-8").splitlines(), 1):
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split(None, 1)
            if len(parts) != 2:
                errors.append(f"malformed line in SHA256SUMS.txt:{lineno}")
                continue
            expected, relpath = parts
            target = ROOT / relpath.lstrip("*")
            if not target.exists():
                errors.append(f"missing file in SHA256SUMS.txt: {relpath}")
                continue
            actual = sha256_file(target)
            if actual != expected:
                errors.append(f"sha256 mismatch for {relpath}: expected {expected}, got {actual}")
            checked += 1

    if errors:
        for e in errors:
            print(f"ERROR: {e}", file=sys.stderr)
        return 1

    print(f"AUDIT_OK lean_files={len(LEAN_FILES)} forbidden_tokens=0 host_path_leaks=0 sha256_checked={checked}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
