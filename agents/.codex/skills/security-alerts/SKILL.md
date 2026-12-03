---
name: security-alerts
description: Find all open GitHub security alerts of the current repo (code scanning, Dependabot, secret scanning), fix the ones that are real for the project, and dismiss the rest with a written reason. Use when the user says "security alerts" or asks to triage a repo's GitHub security alerts.
---

# Security Alerts

Find all open code scanning, Dependabot and secret scanning alerts of the
current repo's GitHub repository. Fix each alert that is a real issue for this
project and dismiss the others with a written reason.

## Assess

- Read the advisory or rule and the flagged code. Trace how the project reaches
  it: shipped app or build and dev tooling, which consumers, and which inputs.
  Check whether those consumers call the affected function or code path.
- An alert is real when the project reaches the affected path with input an
  attacker can influence. Also fix low-risk alerts when the fix is cheap, such
  as a patched version inside the consumers' accepted range.
- Scorecard "Vulnerabilities" alerts repeat OSV advisories from every lockfile
  in the repo, so resolve the underlying advisories. If a Scorecard alert keeps
  reopening, fix the setup that causes it instead of dismissing it again.

## Fix

- Use the smallest fix that works. Try a lockfile refresh within the existing
  range first, then an override for a transitive dependency, then a direct
  bump. Don't force a breaking major onto consumers that don't support it.
  Dismiss instead, and name the upstream change that would allow the fix.
- Check that the patched version resolves and that the affected consumer still
  works, for example by running the code path that uses it.
- Land fixes the way the repo's instructions say. If they don't say, ask
  whether to push to the default branch or open a PR.

## Dismiss

- Pick the dismissal reason that matches the assessment.
- GitHub caps the dismissal comment at 280 characters, so give only the
  deciding facts: what is affected, why the project doesn't reach it, and why
  the fix isn't taken.
- Don't close a secret scanning alert for a real secret. Ask the user to rotate
  it.

## Finish

- List the open alerts again and confirm each one is fixed or dismissed. Fixed
  alerts close only after GitHub rescans the default branch, which can take
  about an hour. Wait for that, and report alerts that stay open with the cause.
- Report each alert as fixed (commit or PR) or dismissed (reason and comment).
  Name the upstream changes that would let a dismissed alert be fixed later.
