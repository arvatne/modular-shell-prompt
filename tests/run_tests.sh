#!/usr/bin/env bash
set -u

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$ROOT/config/prompt.json"
failures=0

fail() {
  printf 'not ok - %s\n' "$1" >&2
  failures=$((failures + 1))
}

ok() {
  printf 'ok - %s\n' "$1"
}

require_file() {
  local path="$1"
  if [[ ! -r "$path" ]]; then
    printf 'missing required file: %s\n' "$path" >&2
    exit 2
  fi
}

require_file "$ROOT/prompt.sh"
require_file "$ROOT/lib/git_segment.sh"
require_file "$CONFIG"

# shellcheck source=/dev/null
source "$ROOT/prompt.sh"

if prompt_load_config "$CONFIG"; then
  ok "config loads"
else
  fail "config loads"
fi

if [[ "$PROMPT_SEGMENTS" == "status git rpc" ]]; then
  ok "segment order"
else
  fail "segment order"
fi

if [[ "$(prompt_segment_status 0)" == "ok" ]]; then
  ok "success status"
else
  fail "success status"
fi

if [[ "$(prompt_segment_status 7)" == "fail:7" ]]; then
  ok "failure status"
else
  fail "failure status"
fi

if [[ "$(prompt_trim_branch feature/long-name 10)" == "feature..." ]]; then
  ok "branch trimming"
else
  fail "branch trimming"
fi

RPC_ENDPOINT="rpc://lab-node"
if [[ "$(prompt_segment_rpc)" == "rpc:rpc://lab-node" ]]; then
  ok "rpc segment"
else
  fail "rpc segment"
fi
unset RPC_ENDPOINT

if [[ -z "$(prompt_segment_rpc)" ]]; then
  ok "rpc segment omitted"
else
  fail "rpc segment omitted"
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if [[ -z "$(cd "$tmp" && prompt_segment_git)" ]]; then
  ok "git segment outside repository"
else
  fail "git segment outside repository"
fi

if command -v git >/dev/null 2>&1; then
  (
    cd "$tmp" || exit 1
    git init -q
    git symbolic-ref HEAD refs/heads/feature/demo
  )
  if [[ "$(cd "$tmp" && prompt_segment_git)" == "git:feature/demo" ]]; then
    ok "git segment branch"
  else
    fail "git segment branch"
  fi
  touch "$tmp/dirty.txt"
  if [[ "$(cd "$tmp" && prompt_segment_git)" == "git:feature/demo*" ]]; then
    ok "git segment dirty marker"
  else
    fail "git segment dirty marker"
  fi
else
  ok "git segment branch skipped"
fi

if (( failures > 0 )); then
  printf '%d failure(s)\n' "$failures" >&2
  exit 1
fi
printf 'all checks passed\n'
