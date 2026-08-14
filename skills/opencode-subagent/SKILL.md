---
name: opencode-subagent
description: Delegate work to the opencode CLI running a cheap model instead of spawning a subagent on the session's own model. Use whenever you would otherwise fan out to a subagent -- a codebase search, a mechanical multi-file edit, a review pass, a long grep -- so the fan-out does not multiply the session's cost.
---

# opencode subagents

A subagent that runs on the same model as the main session multiplies the
bill: five agents cost five sessions. Delegate to `opencode` instead. It bills
separately, it is free at the tier most of this work needs, and for search,
mechanical edits and review passes a cheap model is as good.

The main session stays for judgment: what to build, whether a change is right,
what to tell a person. opencode does the legwork.

## The command

```
oc scout  <dir> "<task>"     # read-only lookup, cheap model, auto-approved
oc review <dir> "<task>"     # read-only review, better model, auto-approved
oc edit   <dir> "<task>"     # may write files, NOT auto-approved
```

`oc roles` prints the model each role currently resolves to. Options:
`--model M`, `--timeout SECONDS`, `--continue` to keep going in the same
opencode session instead of re-explaining the repo, `--quiet` to drop the
trailer.

**Always run it in the background.** Most harnesses re-invoke you when a
background command exits, so do not poll and do not sleep waiting on one. Fire
several at once for independent work and read the results as they land. That
is the whole point: three lookups running while you keep working cost you
nothing.

`scout` and `review` pass opencode's `--auto`, which approves every permission
the run asks for. That is only safe because neither can write. `edit`
deliberately does not get it, so an auto-approved run can never push, delete,
or force a branch with nobody in the loop.

## Writing the task

opencode does not have your conversation. It reads the repo's own agent
instructions and nothing else. So:

- **Name the files.** "Read `src/config.ts`" beats "find the config".
- **Say what the output should be.** "List each call site as `path:line`, no
  prose" or "Return only a unified diff". Otherwise you get an essay you have
  to read, which is the cost you were avoiding.
- **Give it the acceptance check.** "Done when `npm test` is clean."
- **One task per run.** A run told to do three things fails at the second and
  reports that it did all three.

## What to delegate, and what not to

Delegate: finding every call site of a symbol, summarising a long file,
a rename across many files, running a test suite and reporting the failures,
reading a diff and listing suspicious lines, boilerplate a spec already fixes.

Do not delegate: the decision about what to build, anything that talks to a
person, anything that pushes or merges, or a change where you cannot state the
acceptance check up front. If you cannot write down what "done" looks like,
opencode cannot hit it either.

## Do not edit a script while a run is executing it

Bash reads a script incrementally, so editing `oc` (or anything it calls) while
a background run is mid-execution corrupts that run with a syntax error at
whatever line it had not read yet. The file on disk is fine; the running
process is not.

If you need to change the tooling, let the in-flight runs finish first.

## Verify the result

The output is a claim, not a fact. A cheap model reports success on work it
did not do often enough that taking it at face value will bite you.

- If it edited files, read the diff yourself.
- If it says the tests pass, run them yourself.
- If it produced a list, spot check two entries.

Never forward an opencode result to a person, into a commit message, or into a
tracker without checking it first.

## When it is not installed

`oc` is from [oc-agent](https://github.com/Project516/oc-agent). If the command
is missing, say so and work inline rather than silently spawning an expensive
subagent instead.
