# Brief: fix a bug

Copy this file, fill in the angle-bracket parts, and hand it to the agent.

## Goal

Fix <one-sentence description of the bug>. Reproduce it first with a failing
test, then make the test pass.

## Scope

You may change only: <paths, e.g. src/parser/ and tests/parser/>.
Do not touch anything else. If the fix needs a change outside this scope, stop
and ask.

## Done means

- A test that failed before the change now passes.
- `make check` passes locally.
- The change is committed on your branch with a message that says why.
- You have reported what you changed and how you verified it.

## Plan first

Before editing anything, post your plan: the approach and the files you expect
to touch. Wait for approval before you edit.

## Ask, don't guess

If a decision is not yours (user-facing wording, deleting data, changing the
design, anything outside scope), ask a person with the options and your
recommendation rather than choosing silently.
