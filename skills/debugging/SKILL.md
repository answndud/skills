---
name: debugging
description: Restore a broken production service, or find the cause of a bug that is intermittent, hard to reproduce, or still there after a fix attempt. Not for a bug whose cause is already clear, or during work from `TRACK.md` or a handed-over prompt that limits fix attempts.
---

# Debugging

Stop the harm, find the cause with evidence, and stop when the evidence runs out. If real users are affected now, start with the outage; otherwise go to the cause.

## Outage: restore first

1. **Scope.** Establish what is broken, for whom, and since when, from errors, logs, and monitoring. Then look at what changed last: deployments, configuration, data, external services.
2. **Restore.** Propose the fastest safe way back: roll back, turn the feature off, or restart. Say what it undoes and what it could lose, especially when a database change was deployed with the code. Ask before changing production. Save the logs that a restart would erase.
3. **Confirm** with the signal that showed the failure, then tell the user what is working again and what is not. Look for the cause after that.

When money was charged wrongly, data was lost, or personal data may have leaked, also stop the ongoing damage, keep the evidence, and list who is affected. For a leak, tell the user at once that reporting deadlines may already be running, 72 hours in Korea, and that they need to check their obligations.

## Find the cause

1. Establish the expected and observed behavior. Reproduce the failure with the smallest test, script, or request that shows it, away from production. For an intermittent failure, repeat it, run it in parallel, or narrow the timing until it fails often enough to test against.
2. Ask what observation would tell the plausible causes apart. Run the cheapest such check first and change one thing at a time.
3. If a fix is in scope, change the smallest surface that addresses the demonstrated cause, then rerun the original reproduction and the related tests once. For an intermittent failure, report how many attempts ran and how many failed. Remove temporary probes.

For a diagnosis-only request, leave source files unchanged.

## Limits

Stop after three disproved causes or two failed fixes in this session, including any from before this skill started. Fixes that failed in another session do not count. While looking for the cause, also stop when three checks in a row rule nothing out; a round of attempts that fails to reproduce the problem counts as one check. Set the size of a round before starting it. Undo your own failed fix before trying another. Report what was ruled out and how, the leading explanation, and the one check or piece of access that would settle it.

## Finish

After a confirmed fix, add one thing that would have caught the problem: a test, a lint rule, or an alert, whichever is cheapest to keep. Propose it instead when it goes beyond the request.

Report the cause in plain words, the evidence, what was changed, and what remains unverified.
