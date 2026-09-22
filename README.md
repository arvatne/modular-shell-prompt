# modular-shell-prompt

A small academic exercise in shell prompt composition: `.bashrc` installs a `PROMPT_COMMAND` hook, `prompt.sh` renders configured segments, and `config/prompt.json` determines their order. The default sequence reports the previous exit status, the current git branch, and an optional RPC endpoint label. The implementation uses bash builtins plus Python's standard library only for JSON decoding.

## Quick start

Clone the repository into the prompt root and source the entry file from your interactive shell.

```sh
git clone https://github.com/arvatne/modular-shell-prompt.git ~/.config/modular-shell-prompt
printf '%s\n' 'source ~/.config/modular-shell-prompt/.bashrc' >> ~/.bashrc
exec bash -l
```

Set `PROMPT_ROOT` before sourcing if the checkout lives elsewhere.

## Configuration

`PROMPT_CONFIG` points at the JSON document loaded on shell start. Segment order is read from `segments`; unknown segment names are ignored rather than treated as errors.

| Variable / setting | Default | Effect |
| --- | --- | --- |
| `PROMPT_ROOT` | `$HOME/.config/modular-shell-prompt` | Base directory for scripts and config. |
| `PROMPT_CONFIG` | `$PROMPT_ROOT/config/prompt.json` | JSON file defining segment order and labels. |
| `segments` | `["status", "git", "rpc"]` | Ordered list of prompt segments. |
| `status.ok` / `status.fail` | `ok` / `fail` | Labels used for the exit-code segment. |
| `git.show_dirty` | `true` | Append `*` when the worktree has changes. |
| `git.max_branch_length` | `28` | Truncate long branch names. |
| `rpc.env_var` | `RPC_ENDPOINT` | Environment variable read by the rpc segment. |
| `RPC_ENDPOINT` | unset | Endpoint string shown when the rpc segment is enabled. |

The test runner exits `0` when every assertion passes, `1` when an assertion fails, and `2` when the repository layout or config file is missing.

## Example

```text
$ export RPC_ENDPOINT=rpc://lab-node
$ cd ~/src/demo
$ false
fail:1 git:feature/demo* rpc:rpc://lab-node $
```

The trailing `*` appears only when `git status --porcelain` reports a change. A clean worktree omits it.

## Tests

```sh
bash tests/run_tests.sh
```

The suite checks JSON decoding, segment rendering, branch trimming, and the no-repository git path. It uses temporary directories and does not modify your shell configuration.
