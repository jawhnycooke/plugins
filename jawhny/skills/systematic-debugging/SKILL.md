---
name: systematic-debugging
description: Finds the root cause of a bug before fixing it, with pstack's why (the record of how the code got this way) and how (how the code runs now): real logs and state before any hypothesis, one hypothesis at a time, then a fix at the cause per pstack's principle-fix-root-causes, backed by a reproducing test, reproducing only in throwaway clones or temp dirs. Use when hitting any bug, test failure, build failure or unexpected behavior, before proposing a fix.
---

# Systematic Debugging

Adapted from obra/superpowers (MIT) at 8ca22db; its license is in the subaud starter repo at LICENSES/superpowers.
Uses pstack (MIT, Lauren Tan) from harness/pstack/claude-code/skills in jawhnycooke/plugins, cloned at `~/.local/share/pstack-fork`; "this repo" below means that clone.

Find the root cause before attempting a fix. A fix aimed at the symptom moves the failure somewhere else, and each guess that half-works makes the next one harder to read. pstack's principle-fix-root-causes says what a root cause is: the first place the system did something it should not do. Propose a fix only once Phase 1 has told you what is failing and why, for simple-looking bugs too.

Nothing is urgent (the way of working, "Asking and explaining"). Say "I don't know yet" rather than guess a cause.

## Where to Investigate and Reproduce

- **Gather real logs and state first.** Reading is always allowed (the way of working, "Running work"): logs, CI output (`gh run view <id> --log-failed`), the live store, `git log`, config files, process state. Collect them without asking. Mutations stay one explicit step at a time.
- **Reproduce somewhere disposable.** Run reproductions in a throwaway clone or a temp dir (`mktemp -d`), never against a real or shared repo or a live system. A script that runs git in a temp repo unsets the `GIT_*` environment variables first and asserts `git rev-parse --git-dir` is inside its temp dir (the way of working, "Git").
- **Check siblings and history.** Check how sibling repos solve the same thing, whether the failing path is live or legacy, and whether something already shipped resolves the cause on its own; if so, say so and let the user choose (the way of working, "Verifying").

## The Four Phases

Finish each phase before starting the next.

### Phase 1: Real data

1. **Read the error to the end:** stack traces, line numbers, file paths, error codes.
2. **Reproduce it consistently,** in a disposable location. If it doesn't reproduce, gather more data rather than guess.
3. **Find what changed.** Run pstack's why on the failing code: it reads the commits and PR discussions that introduced it and each later change, cites what the authors wrote and marks inferences. A regression usually has its cause in that record. Add `git diff`, new dependencies, config and environment differences.
4. **Find which boundary breaks.** When the system has several components (CI → build → signing, API → service → database), log what enters and leaves each one, run once, and investigate the component where it breaks.
5. **Trace the bad value backwards** to where it originated. See [root-cause-tracing.md](root-cause-tracing.md).

Before reporting that something is missing or wrong, query the underlying source rather than a summary, prove the query can see a case you know exists, and test the boring explanations first (the way of working, "Verifying").

### Phase 2: How it should work

1. **Run pstack's how** on the subsystem when you don't already hold its model: one read-only explorer explains its runtime flow.
2. **Find working examples** in this repo or a sibling, read the reference completely, and list every difference between the working and the broken case.

### Phase 3: One hypothesis at a time

1. **State one hypothesis:** "X is the root cause because Y", specific and written down.
2. **Test it with the smallest change,** one variable at a time, in the disposable reproduction.
3. **Read the result.** Confirmed: Phase 4. Not confirmed: undo the change and form a new hypothesis from what you learned.
4. **When you don't know,** say "I don't understand X yet" and gather more evidence or ask the user one specific question.

### Phase 4: Fix the cause

1. **Write a failing test that reproduces the failure actually seen,** with the test-driven-development skill. Watch it fail for the same reason the bug did.
2. **Make one fix at the root cause.** Ask whether the state that triggered it is legitimate: if it is, handle it where the code broke; if it should never exist, a guard there hides the bug, so fix what produced it. Fix every place with the same fault. No "while I'm here" changes; those are one-line follow-ups.
3. **Prove it** per pstack's principle-prove-it-works: the reproducing test passes, the whole suite passes by its exit code, and the original symptom is gone where it was seen. For anything that touches an external system, a live run reaches it.
4. **If the fix doesn't work,** go back to Phase 1 with what you learned.
5. **When two or three fixes in a row each surface a new error,** the model of the problem is wrong. Stop and bring the user what you found, what each fix revealed, and the design question it raises.
6. **If the cause took a deep dig,** name the cheap, always-on signal that would have shown it at first look, as a follow-up.

## Signs You've Skipped Ahead

Go back to Phase 1 on: "quick fix for now", "just try X", "change several things then run the tests", "skip the test", "it's probably X", or listing fixes before tracing the data. The user's questions are signals too: "Is that actually happening?", "Stop guessing", "We're stuck?".

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "The issue is simple, I don't need the process" | Simple issues have root causes too, and the process is quick for them. |
| "I'll write the test after confirming the fix" | A test written after passes at once and proves nothing about the bug. |
| "I'll reproduce it here, it's quicker" | Reproduce in a temp dir or throwaway clone; the real repo is not a test bench. |
| "One more fix will do it" | After fixes that each surface something new, the model is wrong. Bring it to the user. |
| "I'll add guards everywhere so it can't happen again" | A guard on a state that should never exist hides the bug. Fix what produced it (see defense-in-depth.md). |

## When the Cause Is Outside the Code

If the cause is environmental, timing-dependent or external: write down what you investigated and found, and bring the user the options (handle it with a retry, timeout or clearer error; fix it at its source elsewhere; leave it). Most "no root cause" findings are incomplete investigations, so check Phase 1 was finished first.

## Supporting Files

- [root-cause-tracing.md](root-cause-tracing.md): trace a bug backwards through the call stack to its original trigger.
- [defense-in-depth.md](defense-in-depth.md): after finding the cause, decide which layers the bad value passed through deserve a check.
- [condition-based-waiting.md](condition-based-waiting.md): replace guessed sleeps in flaky tests with waits on the actual condition.
- [find-polluter.sh](find-polluter.sh): run test files one by one to find which one leaves a file or directory behind.
