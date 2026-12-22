---
name: ask-codex
description: "Ask Codex CLI for an independent second opinion while working in Claude Code. Use when the user wants Codex to review a plan, architecture decision, PRD interpretation, implementation approach, or risk assessment. Supports optional bounded loop mode when explicitly requested."
---

# /ask-codex

If a path in this file still shows the `CLAUDE_SKILL_DIR` placeholder instead of a real folder (Codex does not fill it in), read the placeholder as the folder this file is in.

Use this when the user wants an independent Codex review of a plan, architecture decision, implementation approach, PRD interpretation, or risk assessment while working in Claude Code.

This workflow shells out to the Codex CLI. It does not require MCP.

It is written for Claude Code, where Codex is the other model. If you are running inside Codex, do not call the Codex CLI: a workflow never calls its own CLI. Ask Claude instead, with the same prompt and the command under "In Codex" in `${CLAUDE_SKILL_DIR}/../_shared/cross-agent-review.md`, and say in the output that Claude gave the opinion. If Claude is missing or not signed in, use the Fallback at the end.

## Preconditions

- `codex` should be installed and authenticated, and no line in `.rules`, `AGENTS.md` or `CLAUDE.md` may turn Codex off (Policy in `${CLAUDE_SKILL_DIR}/../_shared/cross-agent-review.md`). Read those files before you call it. If either fails, don't block — use the Fallback at the end.
- A request for a Codex review is the go-ahead for the read-only `codex exec` call below. It sends the prompt, and any files Codex reads, to the model provider Codex is set up with (OpenAI by default). Ask before running anything that changes files in the project or sends data anywhere else. That includes asking Claude instead when you are running inside Codex: get the user's OK first, because the prompt goes to a different provider.
- Do not pass secrets, credentials, private production data, or sensitive customer data into the prompt.
- Follow `${CLAUDE_SKILL_DIR}/../_shared/cross-agent-review.md`.

## Default: Single-Pass Review

1. Identify the artifact to review:
   - A plan from the current conversation
   - A file path
   - A diff
   - A proposed architecture or decision
2. Build a concise prompt for Codex:

   ```text
   You are an independent engineering reviewer.
   Do not edit files.
   Do not run write operations.
   Review the plan/artifact below for:
   - incorrect assumptions
   - missing risks
   - simpler alternatives
   - validation gaps
   - questions the primary agent should ask the user

   Return:
   AGREEMENTS:
   DISAGREEMENTS:
   RISKS:
   SUGGESTED CHANGES:
   QUESTIONS:
   VERDICT: APPROVE | REVISE | RETHINK

   <plan/artifact/context>
   ```

3. Verify Codex CLI is available when practical:

   ```bash
   codex --version
   ```

4. Run Codex in read-only mode. Long prompts passed inline as an argument can
   hang `codex exec` — always write the prompt to a temp file and pipe it, in
   a single shell invocation (shell state doesn't survive across tool calls):

   ```bash
   PROMPT_FILE="$(mktemp)"
   cat > "$PROMPT_FILE" <<'EOF'
   ...the full prompt...
   EOF
   codex exec --cd "$PWD" --sandbox read-only - < "$PROMPT_FILE"
   rm -f "$PROMPT_FILE"
   ```

5. Summarize Codex's response for the user:
   - Verdict (APPROVE / REVISE / RETHINK)
   - Agreements
   - Gaps or disagreements
   - Plan changes worth adopting
   - Questions to ask before proceeding
6. Stop and wait for the user.

## Advanced: Bounded Loop

Use loop mode only when the user explicitly asks for a loop, debate, back-and-forth, or "have Claude and Codex work it out."

Rules:

- Maximum 2 rounds by default.
- Maximum 3 rounds if the user explicitly asks, or without asking when a HIGH security, auth, data-loss or concurrency finding is still open with evidence after round 2; say so in the synthesis. Never more than 3.
- A timeout, an error, or no reply from Codex is not approval, and neither is reaching the cap.
- No file edits during the loop.
- Each round must get shorter and more specific.
- Stop early when the remaining disagreement is a product judgment, user preference, or low-impact implementation detail.
- Never ask Codex to call Claude back. The current Claude session owns the loop.

Loop structure:

1. Round 1: Ask Codex for broad critique.
2. Claude summarizes what it accepts, rejects, and wants challenged, as a findings ledger: a stable id per finding (F1, F2, …) with its outcome — fixed, disputed with evidence, or declined as a follow-up ("Findings ledger" in `${CLAUDE_SKILL_DIR}/../_shared/cross-agent-review.md`).
3. Round 2: Ask Codex only about unresolved disagreements or high-risk gaps. Send the ledger plus only the changed parts, and ask Codex to mark each id resolved or still open.
4. Produce final synthesis:

   ```text
   FINAL SYNTHESIS:
   - What both agents agree on
   - What changed in the plan
   - Remaining disagreements
   - User decisions needed
   - Recommended next step
   ```

Then stop and wait.

## Fallback

If `codex` is missing, not authenticated, or blocked, or the repository's rules turn Codex off, say so and perform a local critique instead. When the rules turned it off, send Codex nothing, even if the user asked for it by name; say that changing the rule is the user's call. Do not pretend Codex reviewed it.
