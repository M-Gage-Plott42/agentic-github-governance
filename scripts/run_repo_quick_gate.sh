#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
STRICT=0
PARTIAL=0
WITH_BOUNDARIES=0
BOUNDARY_CONFIG=""
STRICT_BOUNDARIES=0

usage() {
  cat <<'USAGE'
Run the template's high-signal local checks in one command.

Usage:
  bash scripts/run_repo_quick_gate.sh [options]

Options:
  --strict                    Fail if pre-commit is unavailable.
  --with-boundaries           Run storage boundary audit.
  --boundaries-config PATH    Boundary JSON config path.
                              Advisory default: docs/policies/storage_boundaries.example.json
  --strict-boundaries         Require an explicit policy and fail on findings.
  -h, --help                  Show this help.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --strict)
      STRICT=1
      shift
      ;;
    --with-boundaries)
      WITH_BOUNDARIES=1
      shift
      ;;
    --boundaries-config)
      WITH_BOUNDARIES=1
      BOUNDARY_CONFIG="${2:?missing value for --boundaries-config}"
      shift 2
      ;;
    --strict-boundaries)
      WITH_BOUNDARIES=1
      STRICT_BOUNDARIES=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ "$STRICT" -eq 1 && "$WITH_BOUNDARIES" -eq 1 ]]; then
  STRICT_BOUNDARIES=1
fi
if [[ "$STRICT_BOUNDARIES" -eq 1 && -z "$BOUNDARY_CONFIG" ]]; then
  echo "Supply --boundaries-config PATH for a strict audit." >&2
  exit 2
fi
if [[ -n "${SKIP:-}" ]]; then
  if [[ "$STRICT" -eq 1 ]]; then
    echo "Strict verification requires an empty pre-commit SKIP list." >&2
    exit 2
  fi
  PARTIAL=1
fi
if [[ -z "$BOUNDARY_CONFIG" ]]; then
  BOUNDARY_CONFIG="$ROOT/docs/policies/storage_boundaries.example.json"
fi

echo "[quick-gate] ruleset payload smoke"
bash "$ROOT/scripts/smoke_bootstrap_ruleset_payload.sh"

echo "[quick-gate] pre-commit parity"
PRE_COMMIT_CMD=""
if command -v pre-commit >/dev/null 2>&1; then
  PRE_COMMIT_CMD="pre-commit"
elif [[ -x "$ROOT/.venv/bin/pre-commit" ]]; then
  PRE_COMMIT_CMD="$ROOT/.venv/bin/pre-commit"
fi

if [[ -n "$PRE_COMMIT_CMD" ]]; then
  "$PRE_COMMIT_CMD" run --all-files
else
  if [[ "$STRICT" -eq 1 ]]; then
    echo "Required pre-commit executable is missing." >&2
    exit 1
  fi
  PARTIAL=1
  echo "[warn] pre-commit unavailable. Install it for full parity." >&2
fi

if [[ "$WITH_BOUNDARIES" -eq 1 ]]; then
  echo "[quick-gate] storage boundary audit"
  BOUNDARY_ARGS=(--config "$BOUNDARY_CONFIG")
  if [[ "$STRICT_BOUNDARIES" -eq 1 ]]; then
    BOUNDARY_ARGS+=(--strict)
  else
    PARTIAL=1
  fi
  python3 "$ROOT/scripts/check_storage_boundaries.py" "${BOUNDARY_ARGS[@]}"
fi

if [[ "$PARTIAL" -eq 1 ]]; then
  echo "[quick-gate] PARTIAL (missing or advisory checks)"
else
  echo "[quick-gate] OK"
fi
