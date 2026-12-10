---
name: executing-plans
description: Executes an approved implementation plan the pstack way, building independent tasks as parallel workers with pstack's swarm (dependent tasks wait for theirs), then checking the whole change with pstack's blast-radius, reviewing it with pstack's interrogate and proving it works by running it, with findings handled per receiving-code-review. Use when the user has approved a plan from writing-plans, or any written plan, and it is time to implement it.
---

# Executing Plans

Adapted from obra/superpowers (MIT) at 8ca22db; its license is in the subaud starter repo at LICENSES/superpowers.
Uses pstack (MIT, Lauren Tan) from harness/pstack/claude-code/skills in jawhnycooke/plugins, cloned at `~/.local/share/pstack-fork`; "this repo" below means that clone.

pstack skills named here are folders under `harness/pstack/claude-code/skills/` in this repo (`/pstack:<name>` in Claude Code; in Claude Code read pstack's `docs/harness/claude-code.md` once first, which maps pstack's Cursor names). Open each one and follow it; this file only says how they fit the plan and diazo.

**Core principle:** The plan already did the thinking. Build it exactly, prove each task by running its checks and reading the exit codes (pstack's principle-prove-it-works), and leave a record that survives forgetting.

**Continuous execution:** Do not pause to check in with the user between tasks.

**Rulings, not stalls.** Ordinary conflicts, ambiguities and small plan defects: decide them. The spec is the binding authority, the plan is its argument, and judgment settles what neither answers. Record every decision in the report as `Ruling: <what was decided> — <why> — <what it costs if wrong>`, and keep going. Deviating from the plan without a recorded ruling is a decision made in secret.

Stop and bring it to the user for: deleting something that exists only on this machine (one list, one Go, per writing-plans' "Sizing to the Risk"); a security-sensitive action; a side effect outside the worktree that the way of working says to ask about first (a merge, a publish); a genuine design choice between correct approaches that is the user's to make; a finding that makes the accepted plan wrong; and the work going past the plan's scope (see "Stop when it grows").

## In a diazo folder

During a diazo build, post each task and close the build as diazo's `build.md` says. Post a task `done` only once its checks have passed by exit code on the plan branch (below), or, for a task whose work goes through a PR, once the merge response says merged.

## Setup

1. Resolve the canonical clone and workspace from its workspace instructions, then create and confirm the plan's worktree and branch under the way of working's Git rules. Never implement on `main` without the user's explicit consent.
2. Read the plan once: its Scope line, Global Constraints and Review Focus (for a diazo plan, its Summary and every task's Files, Checks and Serves lines). If it names a Spec, read that too: conflicts inside the plan resolve against it. A plan with no reachable spec gets a report note saying so; rulings made without one are provisional.
3. Record the base commit: `BASE=$(git -C <wt> rev-parse HEAD)`.
4. Pick a run directory outside the repo: `${XDG_STATE_HOME:-$HOME/.local/state}/plans/<plan-basename>/`. The report (`report.md`), task briefs, worker worktrees and review package live there, never in the repo.

## Build it: swarm

Follow pstack's swarm skill with the plan as the frame: the done predicate is every task's checks passing, one slice per task.

1. **Waves.** A task that consumes another task's output waits for it. Two tasks whose Files lines overlap never run at the same time: the later one goes in a later wave. Everything else in a wave runs in parallel. A plan of one small task is built inline, in this session, under the Code rules below.
2. **Separate worktrees.** Swarm gives each writing worker its own output (pstack's principle-separate-before-serializing-shared-state), so each parallel worker gets its own worktree and branch off the plan branch's current head: `git -C <wt> worktree add <run-dir>/wt/task-<N> -b <branch>-task-<N>`. Workers run locally (swarm's `environment: "local"`) and commit only in their own worktree. Never two workers in one worktree.
3. **Briefs.** Each brief stands alone, per swarm: `<run-dir>/task-<N>-brief.md` holds the task's full text, the plan's Global Constraints, the interfaces it consumes, the spec path, its worktree, its report path `<run-dir>/task-<N>-report.md`, the Code rules block below, copied word for word, and these instructions: before anything else, read `~/.pi/agent/APPEND_SYSTEM.md` (the way of working) and `~/.pi/agent/AGENTS.md` and follow them; where either conflicts with this brief or with your agent rules (spawning subagents, pushing, opening a PR, creating branches), this brief and those rules win; build the task's tests per the test-driven-development skill; commit as the plan says; put every deviation in the report as a `Ruling:` line; return `PASS`, `ISSUES` or `BLOCKED` with evidence; return `BLOCKED` if the task needs files or features the plan doesn't name. Pick worker models from swarm's `swarm workers` line; where the agent is pi, the `pi-subagent-dispatch` skill names them. Use pstack's arena on a task only when the user asks for it on that task.
4. **Merge back in plan order.** When a wave drains, merge each task branch into the plan branch in plan order (`git -C <wt> merge --no-ff <branch>-task-<N>`), then run that task's checks in `<wt>` and read the exit codes yourself; a worker's "PASS" is not the check. A conflict is yours to resolve as a ruling. Then remove the worker's worktree and branch, and start the next wave from the new head.
5. **Record.** Only when every check passes, append to `report.md`: `Task <N>: complete (commits <base7>..<head7>, checks: <command> → exit <code>)`, and post it `done` in diazo. A task with a failing check gets no line, so a resume picks it up again.
6. **A check fails** or a worker returns `ISSUES`: re-dispatch that task with the failing command and its output. After two re-dispatches still fail, stop and bring it to the user.

`NEEDS_CONTEXT` is a ruling for you to make with the spec as the authority (record it and re-dispatch), unless it is a scope question: that goes to the user. After compaction, trust `report.md` and `git log`: resume at the first task without a line. Redirect long output to a file in the run directory and read its tail.

## Code rules
These pstack principles apply to this task's code; each line is the whole rule.
- Validate input and handle errors at system boundaries (CLI, config, network, external APIs); trust internal types and keep logic pure inside (principle-boundary-discipline).
- Keep the path from a reader's question to its answer short: collapse one-caller wrappers and shrink mutable scope (principle-minimize-reader-load).
- When you make the same correction twice, encode it as a test, lint or check instead of a comment (principle-encode-lessons-in-structure).
- Send bulk output (long logs, test runs, large diffs) to files and keep only summaries in your report (principle-guard-the-context-window).

## Several approved plans

Plans whose builds don't share a worktree start at the same time, each with its own worktree, run directory, report, review and PR. Two plans that would change the same worktree or branch build one after the other, the earlier first. In diazo, post each plan's tasks `building` as they start. The main session coordinates and runs no task commands itself beyond checks and merges.

## Stop when it grows

When fixes keep surfacing new problems, or a worker went past its brief (files or features the plan doesn't name), stop (the way of working, "Stop when it grows"). Bring the user what was added beyond the plan, and why. A scope change is never your call.

## The tripwire

Stop adding checks and bring the user the simplest plan that finishes the job when the user questions the value of a check or a wait ("tedious", "why are we parked"), or a plan reaches its third step asking the user to Go on the same kind of action. The simplest plan names what is left, its risk size (writing-plans, "Sizing to the Risk") and what it drops. Never answer it with another gate.

## Other live sessions

When a run changes paths other sessions use, send one muster message to them saying what moves and when, and proceed unless one objects: silence means go. Never pause sessions one by one and wait on their replies.

## Final Review

When every wave is merged, build the package in the run directory:

```bash
{ git -C <wt> log --oneline "$BASE"..HEAD; git -C <wt> diff "$BASE"...HEAD; } > <run-dir>/review-package.diff
```

1. **Blast radius.** Run pstack's blast-radius on `$BASE...HEAD`: find the one fact the change is safe because of, and prove it with a script against the real code. A risk it confirms is a finding.
2. **Interrogate.** Run pstack's interrogate with that diff as the scope and the plan's intent (its Summary, Review Focus and Checks lines, and the report's `Ruling:` lines) as the intent. Its adversaries come from the `interrogate reviewers` line; seat at least one from a provider family other than the implementer's (where the agent is pi, `pi-subagent-dispatch` names the models). When no other family can run, note the same-family review in the PR and the report. This replaces the single final reviewer; don't skip it or replace it with your own read of the diff.
3. **Prove it works.** Run the real thing per pstack's principle-prove-it-works: the plan's checks and the project's whole suite by exit code, and the feature itself where it can run.

Handle every finding from all three with the receiving-code-review skill:

- **Shows the approved behavior failing in real use:** fix it at the cause, with a test that reproduces it, watched failing, then passing, then the suite. Record `Final: fixed <finding> — <test name> RED→GREEN, suite <N>/<N>`.
- **Wrong:** push back with evidence, recorded as `Final: Ruling: <finding> — <why the code stands> — <cost if wrong>`.
- **Everything else:** `Final: follow-up: <one-liner>` in the report and under "Follow-ups" in your final message.

The review is finished when the approved behavior works and nothing regressed. A re-review, if you ask for one, interrogates the fix commits, not the whole change.

## Finish

Push the branch and open a PR against its base with `gh pr create --body-file`, and enable auto-merge, per the way of working's Git rules (in visual/UX rounds, wait for the user to say the round is done). Don't merge locally.

Once the merge response says merged, remove this run's worktree and its local branch: `git -C <wt> status --porcelain` prints nothing, then `git worktree remove <wt>` and `git branch -d <branch>` (`-D` after a squash merge). Remove any worker worktree or task branch left in the run directory too. If the merge comes after this session ends, the cleaning-up-branches skill's sweep finds it.

Your final message to the user carries, from the report: anything built beyond the plan's scope, every `Ruling:` line in order with its cost if wrong under "Rulings I made", and every follow-up under "Follow-ups". Both lists are exhaustive: your final message is the only place the decisions made on the user's behalf reach the user.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "These two tasks are independent enough to share a worktree" | Parallel workers never share one. Own worktree, or a later wave. |
| "The worker said PASS" | You merge, run the task's checks and read the exit code yourself. |
| "The plan is wrong here, I'll just do the right thing" | Do the right thing and record the ruling. |
| "It's only a bit past the plan, I'll finish it" | Files or features the plan doesn't name are the stop. |
| "I read the diff; interrogate is redundant" | Same author, same blind spots. Interrogate is the fresh context this run buys. |
| "Interrogate found more, so run it again" | Finished when the approved behavior works and nothing regressed. |
| "I'll fix the follow-ups too while I'm in there" | Every follow-up fixed is work the user did not ask for. |

## Example Workflow

```
[Worktree feat/x confirmed; BASE a1b2c3d; run dir ~/.local/state/plans/2026-10-05-feat-x/]
[Waves: 1 = Tasks 1, 2 (no shared files); 2 = Task 3 (consumes Task 1)]
[Wave 1: worktrees wt/task-1, wt/task-2; swarm two workers; both PASS]
[Merge task-1, checks exit 0, post done; merge task-2, checks exit 0, post done]
[Wave 2: Task 3 from the new head; PASS; merged; checks exit 0; done]
[blast-radius: safe because the new flag defaults off, proven by script; interrogate: one verified finding]
[Finding breaks the configured interval the user approved → test RED → GREEN, suite 15/15]
[Push; gh pr create --body-file; auto-merge on]

Rulings I made:
- Task 2: install_hook → installHook (plan typo; cost if wrong: one rename)
Follow-ups:
- README lacks a usage example
```
