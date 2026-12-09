---
name: test-driven-development
description: Builds code test-first with pstack's tdd workflow, writing one failing test per behavior the spec or plan asks for (or one that reproduces the bug actually seen), watched failing and then passing, and nothing beyond. Use when implementing a feature, a bug fix or a behavior change, before writing the implementation code, and when deciding which tests a task needs.
---

# Test-Driven Development

Adapted from obra/superpowers (MIT) at 8ca22db; its license is in the subaud starter repo at LICENSES/superpowers.
Uses pstack (MIT, Lauren Tan) from harness/pstack/claude-code/skills in jawhnycooke/plugins, cloned at `~/.local/share/pstack-fork`; "this repo" below means that clone.

Follow pstack's tdd skill (`harness/pstack/claude-code/skills/tdd/SKILL.md`; `/pstack:tdd` in Claude Code) for each test: understand the behavior, choose the narrowest executable check the codebase already uses, write the failing test, watch it fail for the intended reason, make the smallest change, watch it pass. pstack's tdd is written for bug fixes; here the same workflow runs once per behavior a plan asks for too. Judge each test by pstack's principle-test-behavior-not-implementation.

**Core principle:** If you didn't watch the test fail, you don't know whether it tests the right thing.

## What Gets a Test

A test earns its place by pinning a behavior someone asked for or a failure that happened. The way of working's "Scope" applies to tests like any other code.

- **New project or new feature:** one failing test per behavior the spec or plan asks for, written from its acceptance criteria. The plan's test steps or Checks lines name them; when a spec has no plan, list the behaviors from its acceptance criteria first.
- **Bug fix:** start with a test that reproduces the failure actually seen (the input, the wrong output or the error from the real report or log). It must fail for the same reason the bug did.
- **Behavior change:** change or add the test for the new behavior first, and watch the old code fail it.
- **Not tested:** cases nobody asked for and that haven't happened, "more tests to be safe", trivial code (constants, getters, forwarding), and prose meant for people. Record a case you think matters as a one-line follow-up instead.
- **No practical test path:** when a test would need broad harness setup, brittle mocks or production-only state, use the closest executable check pstack's tdd names (a targeted script, a reproduction command) and say so. Prefer no new test over a bad test.
- **Needs the user's yes:** stress or fuzz runs, and test code larger than the feature it tests (the way of working: checks cost what they guard).
- **The user checks by looking:** what the user can see (layout, motion, colour, the feel of a TUI) is checked by the user looking at the real thing. Give the user the URL or command to see it.
- **Ask the user first:** throwaway prototypes, generated code and configuration files, where a test may cost more than it protects.

## Red, Green, Refactor

- **RED.** One minimal test, a name that says the behavior, real code (mocks only where the real dependency is slow or external). Run it and read the output: it fails rather than errors, with the message you expect, because the behavior is missing. If it passes, it tests something that already exists: fix the test.
- **GREEN.** The simplest code that passes. No options nobody asked for, no refactoring of other code.
- **Verify GREEN.** Run the test, then the project's whole suite (bare `pytest`, `npm test`, `cargo test`, whatever the repo or its CI uses), even when the task named one file. The verdict is the exit code, not piped or summarized output (the way of working, "Verifying"; pstack's principle-prove-it-works). If the test fails, fix the code, not the test. Any failure in the suite, including one you didn't cause, goes in your report by name.
- **REFACTOR.** Only once green: remove duplication, improve names. Keep the tests green and add no behavior.
- **Repeat** for the next behavior the spec or plan asks for. When those are done, the task is done.

Code written before its test is not proven by that test. If you wrote code first, set it aside, write the test, watch it fail without your change, then bring the change back.

When writing or changing a test, adding a mock, or adding test-only helpers, read [writing-good-tests.md](writing-good-tests.md).

## Example: Bug Fix

Bug seen: a form with an empty email was accepted (the report shows the saved record with `email: ""`).

```typescript
test('rejects empty email', async () => {
  const result = await submitForm({ email: '' });
  expect(result.error).toBe('Email required');
});
```

`npm test` → `FAIL: expected 'Email required', got undefined`. Add the check in `submitForm`; `npm test` → exit 0. A whitespace-only email, a malformed one, a missing domain: none were reported, so they are follow-ups, not tests.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Too simple to watch fail" | Watching it fail is one command. Run it. |
| "I'll test after" | A test written after passes at once, which proves nothing. |
| "More tests to be safe" | Test what the spec asks for and what has happened; the rest is a follow-up. |
| "This edge case could happen" | Name when it happened in real use. If you can't, it is a follow-up line. |
| "The test is hard to write" | Hard to test usually means hard to use. Simplify the interface, or use the closest executable check and say so. |
| "I can test the layout with a snapshot" | What the user can see, the user checks by looking. |

## Before Calling It Done

- Each behavior the spec or plan asks for has a test, and each reported bug has a test reproducing it.
- You watched each test fail for the expected reason before implementing.
- The whole suite passes by its exit code, with clean output.
- No tests for cases nobody asked for; those are follow-up lines.
- Report the failing-before run and the passing-after run, as pstack's tdd asks.

For a bug whose cause you don't yet know, use the systematic-debugging skill first; its fix starts with the reproducing test from this skill.
