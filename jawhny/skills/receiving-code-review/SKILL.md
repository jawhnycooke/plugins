---
name: receiving-code-review
description: Handles code review findings, from pstack's interrogate or any reviewer, by verifying each against the code first, fixing at the root cause (pstack's principle-fix-root-causes) only those that show the approved behavior failing in real use and proving the fix by running it (principle-prove-it-works), pushing back on wrong ones with evidence, and sending everything else to one-line follow-ups; the review is finished when the approved behavior works and nothing regressed. Use when a reviewer subagent, the user, or a PR comment returns findings, before changing any code.
---

# Receiving Code Review

Adapted from obra/superpowers (MIT) at 8ca22db; its license is in the subaud starter repo at LICENSES/superpowers.
Uses pstack (MIT, Lauren Tan) from harness/pstack/claude-code/skills in jawhnycooke/plugins, cloned at `~/.local/share/pstack-fork`; "this repo" below means that clone.

A review is evidence to check, not a list of orders. Verify each finding against the code before acting on it, then sort it.

**Core principle:** the ask defines done. A review is finished when the approved behavior works and nothing regressed (the way of working, "Stay on the ask"), not when a reviewer finds nothing.

## The Response Pattern

1. **Read** all the findings before acting on any.
2. **Understand** each one: restate it in your own words, or ask about it.
3. **Verify** it against the code: open the file and line, rerun its command, reproduce the case in a temp dir. pstack's interrogate already reran each finding it kept; read its command and output, and still check the finding against what the user approved.
4. **Sort** it into one of the three outcomes below.
5. **Act** on the fixes one at a time, each with its test.
6. **Report** each finding's outcome in one line.

## Sort Each Finding

**Fix it:** the finding shows the approved behavior failing in real use (a reasonable person using what the user approved gets the wrong result, an error, or a regression of something that worked). Fix it per pstack's principle-fix-root-causes: the first place the system went wrong, not where it surfaced; no guard, retry or swallowed error that hides it; the same fault everywhere it occurs. Under the test-driven-development skill, a test reproduces the finding, watched failing, then passing, then the whole suite. Then prove it per principle-prove-it-works: rerun the finding's own command and read the real output, not a self-report.

**Push back with evidence:** the finding is wrong for this codebase. Say why in one or two sentences and point at the proof (the line, the test, the command output, the spec section). Examples: the code path it describes isn't reachable; the build target makes the "legacy" code necessary; the spec chose this behavior.

**Follow-up line:** everything else. Style, naming, hypothetical cases, things nobody has hit, a reviewer's failing script for an input that hasn't happened, refactors, and improvements beyond the ask. Each gets one line in the report or an issue, and no code (the way of working, "Build for what has happened"). interrogate's "proven by a run" means the failure is real for the input it ran; whether that input happens in real use is still the sort above.

A reviewer's severity label is advice. Grade a finding by what a person using the software gets if it ships.

## Is This Feature Actually Needed?

When a reviewer asks to "implement it properly" (metrics with date filters, a config option, full validation), first `grep` for callers. Unused: "Nothing calls this. Remove it rather than build it out?", a question for the user if removing it changes what they approved. Used: the finding is about real behavior, so sort it as above. If we don't need the feature, don't add it.

## When the Review Is Finished

- The approved behavior works and nothing regressed: the review is finished, even if a reviewer would find more on another pass.
- A reviewer finding something new is not by itself a reason for another pass. New findings get sorted like the rest.
- A re-review, when you ask for one, looks at the fixes (the diff since the reviewed commit), not the whole change again.
- When fixes keep surfacing new problems, or the change goes past what was approved, stop and bring the user what was added (the way of working, "Stop when it grows").

## Unclear Findings

If any finding is unclear, ask about it before implementing any of them: findings are often related, and partial understanding produces the wrong fix.

## By Source

**From the user:** trusted. Implement after understanding, and still ask when the scope is unclear. A finding that goes beyond what the user approved is a new ask: say what it adds and confirm before building it.

**From interrogate, a reviewer subagent or an external reviewer:** check before acting.
- Is it correct for this codebase, stack and platform?
- Would the change break something that works?
- Is there a reason for the current code (a spec decision, a compatibility constraint, a plan ruling)?
- If it conflicts with a decision the user made, bring it to the user rather than act on it.
- If you can't verify it, say so: "I can't verify this without X. Look into it, or leave it as a follow-up?"

## How to Respond

State the fix or the evidence, not a reaction. No "You're absolutely right!", "Great point!" or thanks.

```
Good: "Fixed: empty input now returns the 'Email required' error (test_rejects_empty_email)."
Good: "Not changed: the build target is macOS 10.15, and this API needs 13. The legacy path stays."
Good: "Follow-up: retry on 503 has not happened yet; noted in the report."
Bad:  "You're absolutely right! Let me fix that..."
```

If you pushed back and were wrong, say so plainly and fix it: "Checked: you're right, X does Y. Fixing."

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Fixing before verifying | Check each finding against the code first |
| Fixing everything the reviewer listed | Fix only what breaks the approved behavior; the rest is follow-ups |
| Guarding where the symptom surfaced | Fix where the system first went wrong |
| "Fixed" without rerunning the finding's command | Prove it: rerun it and read the output |
| Another review pass because the last one found something | Finished when the approved behavior works and nothing regressed |
| Building out a feature nobody uses | grep for usage first |
| Accepting a wrong finding to avoid friction | Push back with the evidence |
| Fixing several findings, then testing | One at a time, each with its test |

## GitHub Thread Replies

When replying to inline review comments on GitHub, reply in the comment thread (`gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies`), not as a top-level PR comment. Write the body to a file rather than putting it inline in the shell command (the way of working, "Running work").
