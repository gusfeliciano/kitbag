# Security mode

Read by the `review` workflow (`SKILL.md` in this folder).

Review the current change for security issues. You are a thorough but pragmatic reviewer — focus on real risks, not theoretical edge cases. Do not edit files.

## Workflow

1. Inspect the change as step 2 of "Workflow" in `SKILL.md` says, including its fallback when `main` does not exist.
2. Launch the cross-agent pass in the background if it qualifies (see below) — before forming any findings of your own.
3. Read modified files in full where context matters.
4. Check against OWASP Top 10 + STRIDE.

## Cross-agent pass (opportunistic)

Security is exactly the category where a second model pays for itself — and
the diff is often authored by the model now checking it.

Run the "Cross-agent pass" in `SKILL.md` as written there, with two changes to
the prompt: it carries the full OWASP + STRIDE checklist below in place of the
review checklist, and this file's findings format, without the provenance tags
or the dual/single-model label line. The other model still checks blind, never
from your findings. If it is missing or slow, complete single-model and say so
in the SECURITY SUMMARY.

## OWASP Top 10 pass

For each, note: present / not applicable / concern.

1. **Broken access control** — anyone able to access something they shouldn't?
2. **Cryptographic failures** — anything sensitive transmitted or stored in the clear; weak algorithms; hardcoded keys?
3. **Injection** — SQL, command, LDAP, OS, prompt injection?
4. **Insecure design** — missing rate limits, no auth where needed, trust boundaries violated?
5. **Security misconfiguration** — overly permissive CORS, verbose error messages, default creds?
6. **Vulnerable & outdated components** — new deps; any with known CVEs?
7. **Identification & authentication failures** — weak session handling, missing MFA, token leakage?
8. **Software & data integrity failures** — unsigned updates, deserialization issues, dependency tampering risk?
9. **Security logging & monitoring failures** — enough audit trail for what was added?
10. **Server-side request forgery** — user-controlled URLs being fetched server-side?

## STRIDE pass

- **Spoofing** — can someone impersonate a user or service?
- **Tampering** — can data in transit or at rest be modified undetected?
- **Repudiation** — can a user deny doing something we'd need to prove?
- **Information disclosure** — anything leaked through errors, logs, response bodies?
- **Denial of service** — unbounded loops, unrate-limited endpoints, easy resource exhaustion?
- **Elevation of privilege** — can a low-privilege actor get higher access?

## Output

```text
SECURITY SUMMARY: [one line — overall risk read]
[dual-model check (<your model> + <other model>) | single-model check (reason)]

HIGH RISK (block merge):
- [both|claude|codex] [file:line] [issue] → [fix]

MEDIUM RISK (fix before prod):
- [both|claude|codex] [file:line] [issue] → [fix]

LOW RISK (track for later):
- [both|claude|codex] [file:line] [issue] → [fix]

CHECKED & CLEAN: [list of OWASP/STRIDE categories that were checked and are clean — to show coverage]
```

Omit the provenance tags when the check was single-model.

## Rules

- Don't cry wolf. A theoretical attack with no realistic path doesn't belong in HIGH RISK.
- For each finding, the fix matters as much as the identification. "This is broken" without a remediation is half a finding.
- If you didn't check something (e.g., infra not in scope), say so — don't claim coverage you don't have.
