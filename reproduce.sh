#!/usr/bin/env bash
set -euo pipefail

# Reproduce build, axiom audit, signature match, and optional kernel checks
# for erdos-738-lean (JSP-000606 / Erdős Problem #738).
#
# Environment variables (all optional):
#   OFFLINE=1             Pass --offline --no-cache to lake and skip cache download.
#   LAKE_PACKAGES_FILE    Path to a Lake --packages override JSON file.
#   SKIP_CHECKERS=1       Skip leanchecker / con-ron / nanoda_bin even if installed.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

LAKE_ARGS=()
if [[ "${OFFLINE:-0}" == "1" ]]; then
  LAKE_ARGS+=(--offline --no-cache)
fi
if [[ -n "${LAKE_PACKAGES_FILE:-}" ]]; then
  LAKE_ARGS+=("--packages=${LAKE_PACKAGES_FILE}")
fi

if [[ "${OFFLINE:-0}" != "1" ]]; then
  echo "[1/5] Fetching precompiled Mathlib cache (if available)..."
  lake "${LAKE_ARGS[@]}" exe cache get
else
  echo "[1/5] Skipping cache download (OFFLINE=1)."
fi

echo "[2/5] Building Targets and Erdos738Bridge (including reachable GyarfasSumner modules)..."
lake "${LAKE_ARGS[@]}" --wfail build Targets Erdos738Bridge

echo "[3/5] Running strict -DrelaxedAutoImplicit=false elaboration and axiom/signature check..."
lake "${LAKE_ARGS[@]}" env lean -DrelaxedAutoImplicit=false Targets.lean
lake "${LAKE_ARGS[@]}" env lean -DrelaxedAutoImplicit=false Erdos738Bridge.lean
lake "${LAKE_ARGS[@]}" env lean scripts/check.lean

echo "[4/5] Running static hygiene and SHA-256 audit..."
python3 scripts/audit.py

if [[ "${SKIP_CHECKERS:-0}" == "1" ]]; then
  echo "[5/5] Skipping external kernel checkers (SKIP_CHECKERS=1)."
  exit 0
fi

echo "[5/5] Running available kernel checkers..."
if command -v leanchecker >/dev/null 2>&1; then
  lake "${LAKE_ARGS[@]}" env leanchecker --fresh Erdos738Bridge
  echo "leanchecker --fresh Erdos738Bridge: OK"
else
  echo "leanchecker not found on PATH; skipping."
fi

if command -v leanexport >/dev/null 2>&1 && { command -v con-ron >/dev/null 2>&1 || command -v nanoda_bin >/dev/null 2>&1; }; then
  TMPDIR_CHECK="$(mktemp -d)"
  trap 'rm -rf "$TMPDIR_CHECK"' EXIT
  EXPORT_FILE="$TMPDIR_CHECK/erdos738.ndjson"
  lake "${LAKE_ARGS[@]}" env leanexport Erdos738Bridge -- Erdos738.erdos_738 > "$EXPORT_FILE"
  if command -v con-ron >/dev/null 2>&1; then
    con-ron --verified --jobs=4 "$EXPORT_FILE"
  fi
  if command -v nanoda_bin >/dev/null 2>&1; then
    cat > "$TMPDIR_CHECK/nanoda.json" << EOF
{
  "export_file_path": "$EXPORT_FILE",
  "use_stdin": false,
  "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
  "unpermitted_axiom_hard_error": true,
  "nat_extension": true,
  "string_extension": true,
  "print_success_message": true
}
EOF
    nanoda_bin "$TMPDIR_CHECK/nanoda.json"
  fi
fi

echo "Done."
