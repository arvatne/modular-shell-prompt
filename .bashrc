# shellcheck shell=bash
# Interactive entry point for the modular prompt.

case $- in
  *i*) ;;
  *) return 0 ;;
esac

PROMPT_ROOT="${PROMPT_ROOT:-$HOME/.config/modular-shell-prompt}"
export PROMPT_ROOT

if [[ ! -r "$PROMPT_ROOT/prompt.sh" ]]; then
  printf 'modular prompt: missing %s\n' "$PROMPT_ROOT/prompt.sh" >&2
  return 1
fi

# shellcheck source=/dev/null
source "$PROMPT_ROOT/prompt.sh"

prompt_bootstrap() {
  local config="${PROMPT_CONFIG:-$PROMPT_ROOT/config/prompt.json}"
  if ! prompt_load_config "$config"; then
    printf 'modular prompt: cannot load %s\n' "$config" >&2
    return 1
  fi
  PROMPT_COMMAND='prompt_render'
}
prompt_bootstrap
