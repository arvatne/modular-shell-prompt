#!/usr/bin/env bash
# Git helpers for the modular prompt.

prompt_git_branch() {
  local branch
  if branch="$(git symbolic-ref --short -q HEAD 2>/dev/null)"; then
    :
  elif branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"; then
    :
  else
    return 1
  fi
  if [[ -z "$branch" || "$branch" == "HEAD" ]]; then
    return 1
  fi
  prompt_trim_branch "$branch" "${PROMPT_GIT_MAX_BRANCH:-28}"
}

prompt_trim_branch() {
  local branch="$1"
  local limit="${2:-28}"
  if ! [[ "$limit" =~ ^[0-9]+$ ]] || (( limit < 4 )); then
    limit=28
  fi
  if (( ${#branch} <= limit )); then
    printf '%s' "$branch"
  else
    printf '%s...' "${branch:0:limit-3}"
  fi
}

prompt_git_dirty() {
  local output
  output="$(git status --porcelain 2>/dev/null)" || return 1
  [[ -n "$output" ]]
}
