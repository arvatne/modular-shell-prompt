#!/usr/bin/env bash
# Renderer for the modular prompt. Source from .bashrc; do not execute directly.

PROMPT_LIB_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib"
if [[ -r "$PROMPT_LIB_DIR/git_segment.sh" ]]; then
  # shellcheck source=/dev/null
  source "$PROMPT_LIB_DIR/git_segment.sh"
fi

PROMPT_SEGMENTS="status git rpc"
PROMPT_SEPARATOR=" "
PROMPT_STATUS_OK="ok"
PROMPT_STATUS_FAIL="fail"
PROMPT_GIT_SHOW_DIRTY="true"
PROMPT_GIT_MAX_BRANCH="28"
PROMPT_RPC_ENV_VAR="RPC_ENDPOINT"
PROMPT_RPC_LABEL="rpc"

prompt_load_config() {
  local file="${1:-}"
  local assignments=""
  if [[ -z "$file" || ! -r "$file" ]]; then
    return 1
  fi
  if ! assignments="$(python3 - "$file" <<'PY'
import json
import shlex
import sys

path = sys.argv[1]
try:
    with open(path, 'r', encoding='utf-8') as handle:
        cfg = json.load(handle)
except (OSError, json.JSONDecodeError):
    raise SystemExit(1)

segments = cfg.get('segments', ['status', 'git', 'rpc'])
if not isinstance(segments, list):
    segments = ['status', 'git', 'rpc']
segments = [str(item) for item in segments if str(item).strip()]
separator = str(cfg.get('separator', ' '))
status = cfg.get('status', {})
git_cfg = cfg.get('git', {})
rpc_cfg = cfg.get('rpc', {})

def value(mapping, key, default):
    if isinstance(mapping, dict):
        return mapping.get(key, default)
    return default

def flag(mapping, key, default):
    raw = value(mapping, key, default)
    return 'true' if raw is True else 'false'

def quote(item):
    return shlex.quote(str(item))

print('PROMPT_SEGMENTS=%s' % quote(' '.join(segments)))
print('PROMPT_SEPARATOR=%s' % quote(separator))
print('PROMPT_STATUS_OK=%s' % quote(value(status, 'ok', 'ok')))
print('PROMPT_STATUS_FAIL=%s' % quote(value(status, 'fail', 'fail')))
print('PROMPT_GIT_SHOW_DIRTY=%s' % quote(flag(git_cfg, 'show_dirty', True)))
print('PROMPT_GIT_MAX_BRANCH=%s' % quote(value(git_cfg, 'max_branch_length', 28)))
print('PROMPT_RPC_ENV_VAR=%s' % quote(value(rpc_cfg, 'env_var', 'RPC_ENDPOINT')))
print('PROMPT_RPC_LABEL=%s' % quote(value(rpc_cfg, 'label', 'rpc')))
PY
  )"; then
    return 1
  fi
  eval "$assignments"
}

prompt_segment_status() {
  local code="${1:-0}"
  if (( code == 0 )); then
    printf '%s' "$PROMPT_STATUS_OK"
  else
    printf '%s:%s' "$PROMPT_STATUS_FAIL" "$code"
  fi
}

prompt_segment_git() {
  local branch dirty=""
  branch="$(prompt_git_branch 2>/dev/null)" || return 0
  if [[ -z "$branch" ]]; then
    return 0
  fi
  if [[ "$PROMPT_GIT_SHOW_DIRTY" == "true" ]] && prompt_git_dirty; then
    dirty="*"
  fi
  printf 'git:%s%s' "$branch" "$dirty"
}

prompt_segment_rpc() {
  local name="${PROMPT_RPC_ENV_VAR:-RPC_ENDPOINT}"
  local endpoint="${!name:-}"
  if [[ -n "$endpoint" ]]; then
    printf '%s:%s' "$PROMPT_RPC_LABEL" "$endpoint"
  fi
}

prompt_join_segment() {
  local current="$1"
  local piece="$2"
  if [[ -z "$piece" ]]; then
    printf '%s' "$current"
  elif [[ -z "$current" ]]; then
    printf '%s' "$piece"
  else
    printf '%s%s%s' "$current" "$PROMPT_SEPARATOR" "$piece"
  fi
}

prompt_render() {
  local code=$?
  local name piece out=""
  for name in $PROMPT_SEGMENTS; do
    piece=""
    case "$name" in
      status) piece="$(prompt_segment_status "$code")" ;;
      git) piece="$(prompt_segment_git)" ;;
      rpc) piece="$(prompt_segment_rpc)" ;;
      *) piece="" ;;
    esac
    out="$(prompt_join_segment "$out" "$piece")"
  done
  PS1="${out}\$ "
}
