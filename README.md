# oc-agent

Delegate a coding agent's subagent work to [opencode](https://opencode.ai) so
the fan-out does not multiply the bill.

Coding agents spin up subagents constantly: find every call site, summarise
this file, rename that symbol, review this diff. Those subagents usually run on
the same model as the main session, so five of them cost five sessions. Almost
none of that work needs a frontier model.

`oc` runs them on opencode instead, which bills separately and is free at the
tier this work needs. One command, three roles, and a skill that teaches the
agent when to reach for it.

```
oc scout  . "list every call site of parseConfig as path:line, no prose"
oc review . "review the staged diff for correctness bugs"
oc edit   . "rename fooBar to foo_bar across src/, done when npm test is clean"
```

## Install

Needs `bash`, `timeout` (coreutils), and [opencode](https://opencode.ai) on
PATH.

```
git clone https://github.com/Project516/oc-agent.git
cd oc-agent
./install.sh
```

That symlinks `oc` into `~/.local/bin`, links the skill into Claude Code
(`~/.claude/skills`) and opencode (`~/.config/opencode/skill`) if either is
installed, and writes a starter config. Everything is a symlink back into the
checkout, so `git pull` is the whole update path.

## Roles

| Role | Model | Can write | Permissions |
|---|---|---|---|
| `scout` | `$OC_MODEL_SCOUT` | no | auto-approved |
| `review` | `$OC_MODEL_REVIEW` | no | auto-approved |
| `edit` | `$OC_MODEL_EDIT` | yes | **not** auto-approved |

All three default to a free model. `review` exists so you can point it at
something stronger, not because it ships pointed there: a default that fails
with `Insufficient balance` is worse than a weaker default that works.

The two read-only roles pass opencode's `--auto`, which approves every
permission the run asks for. `edit` never does. An auto-approved writer could
push, delete, or force a branch with nobody in the loop, and a tool for saving
money should not introduce that.

`oc roles` prints what each currently resolves to.

## Configure

`~/.config/oc-agent/config` is sourced as shell. Every value is also an
environment variable, which wins for a single run.

```sh
OC_MODEL_SCOUT=opencode/deepseek-v4-flash-free
OC_MODEL_REVIEW=opencode/deepseek-v4-pro
OC_TIMEOUT=600
```

See `config.example` for the full set. Run `opencode models` to see what your
account can reach; the defaults assume a free tier for the cheap roles and will
need changing if yours does not have them.

## Options

```
oc <role> <dir> <prompt> [--model M] [--timeout N] [--continue] [--quiet]
```

- `--continue` resumes the previous opencode session in that directory, which
  is how you ask a follow-up without re-explaining the repo.
- Every run is logged to `$OC_LOG_DIR` (default `$TMPDIR/oc-agent`). On
  failure the last 40 lines go to stderr and the path is printed.
- The exit status is opencode's, except `124` for a timeout.

## Using it well

The skill in `skills/opencode-subagent` is the real documentation, and it is
what gets loaded into the agent. Three things it insists on:

- **Run it in the background.** Most harnesses re-invoke the agent when a
  background command exits. Firing three lookups and carrying on is the point.
- **Say what the output should be.** "Each call site as `path:line`, no prose."
  Otherwise you get an essay you have to read, which is the cost you were
  avoiding.
- **Verify the result.** A cheap model reports success on work it did not do.
  Read the diff, run the tests, spot check the list.

## License

AGPL-3.0-or-later. See `LICENSE`.
