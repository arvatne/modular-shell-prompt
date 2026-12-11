#!/usr/bin/env bash
set -u

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/prompt.sh"

if prompt_load_config "$ROOT/config/does-not-exist.json"; then
  printf 'expected missing config to fail\n' >&2
  exit 1
fi
printf 'missing config check passed\n'
