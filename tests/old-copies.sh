#!/usr/bin/env bash
# Tests for skills/setup/scripts/old-copies. Run: bash tests/old-copies.sh
# Everything happens in a temporary folder with invented repositories. No network.
set -uo pipefail
export LC_ALL=C GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
HERE="$(cd "$(dirname "$0")/.." && pwd -P)"; S="$HERE/skills/setup/scripts/old-copies"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'chflags -R nouchg "$T" 2>/dev/null; rm -rf "$T"' EXIT   # one test locks a file
pass=0; fail=0
ok()   { pass=$((pass + 1)); }
no()   { fail=$((fail + 1)); printf 'FAIL: %s\n' "$1"; [ -z "${2:-}" ] || printf '%s\n' "$2" | sed 's/^/      /' | head -30; }
t()    { local want="$1" text="$2" name="$3" out rc; shift 3; out="$("$@" 2>&1)"; rc=$?   # exit code, text it must print, name, command
         if [ "$rc" = "$want" ] && { [ -z "$text" ] || grep -qF -- "$text" <<< "$out"; }; then ok; else no "$name (exit $rc, wanted $want: $text)" "$out"; fi; }
lacks(){ local text="$1" name="$2" out; shift 2; out="$("$@" 2>&1)"; if grep -qF -- "$text" <<< "$out"; then no "$name (should not print: $text)" "$out"; else ok; fi; }
yes()  { local name="$1"; shift; if "$@" >/dev/null 2>&1; then ok; else no "$name"; fi; }
not()  { local name="$1"; shift; if "$@" >/dev/null 2>&1; then no "$name"; else ok; fi; }
w()    { mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" > "$1"; }
save() { git add -A && git commit -qm "$1"; }
snap() { ( cd "$1" && find . -path ./.git -prune -o \( -type f -o -type l \) -print | sort | while IFS= read -r f; do printf '%s %s %s\n' "$f" "$([ -x "$f" ] && echo x || echo -)" "$(if [ -L "$f" ]; then readlink "$f"; else git hash-object --no-filters "$f"; fi)"; done ); }
id()   { "$S" list --project "$P" "$@" | sed -n 's/^PLAN: \([0-9a-f]*\) .*/\1/p'; }

# A made-up published Kitbag with three versions, and a made-up older kit.
export KITBAG_REPO="$T/pub" KITBAG_GITHUB="$T/hub"
git init -q -b main "$T/pub"; cd "$T/pub" || exit 1
w skills/start/SKILL.md 'start one'; w skills/review/SKILL.md 'review one'; w skills/_shared/contract.md 'contract one'
w skills/update-memory/SKILL.md 'update one'; w skills/codex-loop/SKILL.md 'loop one'; w skills/review/scripts/run 'echo one'; chmod +x skills/review/scripts/run
# shellcheck disable=SC2016
w skills/diagnose/SKILL.md 'read ${CLAUDE_SKILL_DIR}/../_shared/contract.md and ${CLAUDE_SKILL_DIR}/../update-memory/SKILL.md'
w 'skills/review/with space.md' 'space one'; save one
w skills/start/SKILL.md 'start two'; w skills/review/SKILL.md $'review two\nline b\nline c'; save two
git rm -qr skills/diagnose skills/codex-loop; w skills/start/SKILL.md 'start three'; save three
mkdir -p "$T/hub/acme"; git init -q -b main "$T/hub/acme/oldkit.git"; cd "$T/hub/acme/oldkit.git" || exit 1
for n in start review runbook sync-upstream update-memory; do w .claude/commands/$n.md "old $n"; w .agents/skills/$n/SKILL.md "codex $n"; done; save old

fresh() { # a project holding version $1 of the published copies
  P="$(mktemp -d "$T/p.XXXXXX")"; git init -q -b main "$P"; cd "$P" || exit 1
  mkdir -p .claude; git -C "$T/pub" archive "$1" skills | tar -x -C .claude
  w memory-bank/activeContext.md 'focus'; w .rules 'rule'; w AGENTS.md $'# Project\n- `/start` opens\n- `/kitbag:start` is new\n- `codex-loop` loops\nSee `.claude/skills/_shared/contract.md`.\nKeep docs/start and /starting.'
  save init; }
older() { # a project holding the older kit
  P="$(mktemp -d "$T/p.XXXXXX")"; git init -q -b main "$P"; cd "$P" || exit 1
  cp -R "$T/hub/acme/oldkit.git/.claude" "$T/hub/acme/oldkit.git/.agents" .; w AGENTS.md '- `/start` / `$start` opens'; save init; }

# list: nothing changes, everything unedited goes, retired ones included
plain() {
fresh main~2; before="$(snap "$P")"
t 0 "REMOVE, unedited. What replaces each:" "list shows what goes" "$S" list --project "$P"
t 0 "nothing in Kitbag replaces them:" "retired ones are shown apart" "$S" list --project "$P"
t 0 "(5 workflows, 8 files)" "all of them are in the plan, _shared not counted as a workflow" "$S" list --project "$P"
lacks "KEEP:" "an unedited project has nothing to keep" "$S" list --project "$P"
t 0 "NEEDS the kitbag-delivery plugin, for: codex-loop, review" "the pack is asked for" "$S" list --project "$P"
[ "$before" = "$(snap "$P")" ] && ok || no "list changed the project"
yes "list left no trace in Git" test ! -e "$P/.git/kitbag-moved"

# instruction files: only the lines that name what goes
t 0 'AGENTS.md:2:' "a /name line is found" "$S" list --project "$P"
t 0 'AGENTS.md:4:' "a retired name in backticks is found" "$S" list --project "$P"
t 0 'AGENTS.md:5:' "an old path is found" "$S" list --project "$P"
lacks 'AGENTS.md:3:' "a plugin name is not flagged" "$S" list --project "$P"
lacks 'AGENTS.md:6:' "docs/start and /starting are not flagged" "$S" list --project "$P"

# the project must end up saying how to get the plugin, once
t 0 "INSTALL LINE MISSING" "no install line yet" "$S" list --project "$P"
printf '%s\n' '# Project' '' '## Kitbag workflows' '' '`start` opens a session, `setup` fills a blank bank.' > "$P/AGENTS.md"
t 0 'AGENTS.md:3:' "a section with bare names is found by its heading" "$S" list --project "$P"
printf '\nclaude plugin install kitbag@kitbag\n' >> "$P/AGENTS.md"
lacks "AGENTS.md:3:" "a section that has the install line is done" "$S" list --project "$P"; lacks "INSTALL LINE" "and so is the project" "$S" list --project "$P"
git -C "$P" checkout -q AGENTS.md; before="$(snap "$P")"

# linked instruction files: each real file once, and backed up
mkdir "$P/docs"; mv "$P/AGENTS.md" "$P/docs/AGENTS.md"; ln -s docs/AGENTS.md "$P/AGENTS.md"; ln -s AGENTS.md "$P/CLAUDE.md"
t 0 "docs/AGENTS.md:2:" "the real file is named" "$S" list --project "$P"; lacks "CLAUDE.md:2:" "not once per link" "$S" list --project "$P"
i="$(id)"; linked="$(snap "$P")"; "$S" remove --plan "$i" --project "$P" > "$T/plain.out"; w "$P/docs/AGENTS.md" changed; sed -n 's/^UNDO: //p' "$T/plain.out" | bash
[ "$linked" = "$(snap "$P")" ] && ok || no "undo misses a linked instruction file" "$(diff <(echo "$linked") <(snap "$P"))"
printf 'x\n' > "$T/outside.md"; rm "$P/CLAUDE.md"; ln -s "$T/outside.md" "$P/CLAUDE.md"; t 0 "CLAUDE.md is a link to a file outside this project" "a file outside is left alone" "$S" list --project "$P"
for n in 1 2 3 4 5 6 7 8 9 10 11 12 13 14; do echo 'See `.claude/skills/start/SKILL.md`.'; done > "$P/notes.md"; git -C "$P" add notes.md
t 0 "CLAUDE.md is a link to a file outside this project" "and is still said when many other files name the copies" "$S" list --project "$P"; git -C "$P" rm -qf notes.md
rm -rf "$P/docs" "$P/AGENTS.md" "$P/CLAUDE.md" "$P/.git/kitbag-moved"; git -C "$P" checkout -q .

# remove: only with the right plan, and it can be undone byte for byte
t 2 "remove needs --plan" "remove without a plan" "$S" remove --project "$P"
t 3 "Nothing was changed" "remove with a wrong plan" "$S" remove --plan 0000000000 --project "$P"
[ "$before" = "$(snap "$P")" ] && ok || no "a refused remove changed the project"
i="$(id)"; t 0 "REMOVED: 5 workflows, 8 files" "remove does the plan" "$S" remove --plan "$i" --project "$P"
yes "the copies are gone" test ! -e "$P/.claude"
yes "the bank stays" grep -qx focus "$P/memory-bank/activeContext.md"; yes "the rules stay" grep -qx rule "$P/.rules"
yes "nothing is staged or committed" test "$(git -C "$P" log --oneline | wc -l | tr -d ' ')$(git -C "$P" diff --cached --name-only)" = 1
B="$(ls -d "$P"/.git/kitbag-moved/*)"; w "$P/AGENTS.md" changed; cp -pR "$B/." "$P/"
[ "$before" = "$(snap "$P")" ] && ok || no "undo does not give the original back" "$(diff <(echo "$before") <(snap "$P"))"

# a second run finds nothing, and still points at lines nobody fixed
"$S" remove --plan "$(id)" --project "$P" >/dev/null
t 0 "Nothing to remove" "a second run has nothing to do" "$S" list --project "$P"
t 0 'AGENTS.md:2:' "leftover names are still reported after the move" "$S" list --project "$P"
w "$P/AGENTS.md" 'Run `/kitbag:start`. In Codex, `$start` and `$codex-loop`.'
lacks "INSTRUCTION FILES" "a fixed file is clean, Codex names included" "$S" list --project "$P"
}

# edited copies are left until the user decides
edits() {
fresh main~1; printf 'my line\n' >> "$P/.claude/skills/review/SKILL.md"; w "$P/.claude/skills/review/mine.md" extra
t 0 "DECIDE, edited or from somewhere else" "an edited copy is set apart" "$S" list --project "$P"
lacks "NEEDS the kitbag-delivery" "a copy nobody decided on does not ask for the pack" "$S" list --keep codex-loop --project "$P"
t 0 "NEEDS the kitbag-delivery plugin, for: review" "it does once it is going" "$S" list --keep codex-loop --edited review --project "$P"
t 0 "2 of 4 files unedited; now /kitbag-delivery:review" "it says how much was edited" "$S" list --project "$P"
t 0 "+my line" "diff shows the edit" "$S" diff --project "$P"
lacks "+review two" "diff compares with the closest version, not the newest or oldest" "$S" diff --project "$P"
t 0 "mine.md: never published" "diff names an added file" "$S" diff review --project "$P"
t 0 "No edited copies by that name" "diff of an unedited one" "$S" diff start --project "$P"
i="$(id)"; "$S" remove --plan "$i" --project "$P" >/dev/null; yes "the edited copy is still there" grep -qx 'my line' "$P/.claude/skills/review/SKILL.md"
not "the unedited one is gone" test -e "$P/.claude/skills/start"
t 3 "not the ones in plan" "a plan made without --edited does not cover it" "$S" remove --plan "$i" --edited review --project "$P"
t 0 "REMOVED: 1 workflows, 4 files" "an agreed edited copy goes" "$S" remove --plan "$(id --edited review)" --edited review --project "$P"
yes "and its text is in the backup" grep -rqx 'my line' "$P/.git/kitbag-moved"
}

# the user's own workflows are never removed
own() {
fresh main; w "$P/.claude/skills/mine/SKILL.md" own; w "$P/.claude/commands/launch.md" own
t 0 "not from a kit" "an own workflow is kept" "$S" list --project "$P"
t 3 "yours to delete" "it cannot be removed by --edited" "$S" list --edited mine --project "$P"
"$S" remove --plan "$(id)" --project "$P" >/dev/null; yes "own skill survives" test -f "$P/.claude/skills/mine/SKILL.md"; yes "own command survives" test -f "$P/.claude/commands/launch.md"
fresh main; w "$P/.claude/commands/start.md" 'my own start'
t 2 "say skills/start or commands/start" "one name, two copies: it asks which" "$S" list --edited start --project "$P"
t 0 "commands/start" "both are listed by their full name" "$S" list --project "$P"
w "$P/.claude/settings.json" '{ "hooks": { "Stop": [{ "command": "cat .claude/skills/start/SKILL.md" }] } }'
t 0 ".claude/settings.json:1:cat .claude/skills/start/SKILL.md" "a hook on the copy that goes is reported although a command with its name stays" "$S" list --project "$P"
rm "$P/.claude/settings.json"
i="$(id --keep skills/start --edited commands/start)"; "$S" remove --plan "$i" --keep skills/start --edited commands/start --project "$P" >/dev/null
yes "the one kept by full name stays" test -f "$P/.claude/skills/start/SKILL.md"; not "the one agreed by full name goes" test -e "$P/.claude/commands/start.md"
fresh main; w "$P/.claude/commands/start.md" 'my own start'; "$S" remove --plan "$(id)" --project "$P" >/dev/null
yes "an own command survives the removal of a copy with its name" grep -qx 'my own start' "$P/.claude/commands/start.md"
fresh main; w "$P/.claude/commands/review.md" 'my own review'
t 0 "matches no published version" "an own file with a kit's name is not taken for the kit's" "$S" list --project "$P"
fresh main; mkdir -p "$P/.claude/skills/update-memory"; cp "$P/.claude/skills/start/SKILL.md" "$P/.claude/skills/update-memory/SKILL.md"
t 0 "DECIDE, edited" "published text under another name is not unedited" "$S" list --project "$P"
}

# keeping one keeps what it points at
keeps() {
fresh main~2
t 0 "diagnose needs it" "keep brings along what it needs" "$S" list --keep diagnose --project "$P"
"$S" remove --plan "$(id --keep diagnose)" --keep diagnose --project "$P" >/dev/null
for f in diagnose/SKILL.md _shared/contract.md update-memory/SKILL.md; do yes "kept: $f" test -f "$P/.claude/skills/$f"; done; not "start is gone" test -e "$P/.claude/skills/start"
fresh main; w "$P/.claude/skills/mine/SKILL.md" 'see ../_shared/contract.md'
t 0 "mine needs it" "an own workflow keeps the shared files it uses" "$S" list --project "$P"
t 2 "no copied workflow is called" "a mistyped name" "$S" list --keep nosuch --project "$P"
}

# the older kit: found through the project's own note, or named with --from
oldkit() {
older; lacks "runbook              unedited" "unknown without its repository" "$S" list --project "$P"
t 0 "KEEP:" "a kit nobody named is left alone" "$S" list --project "$P"
t 0 "(5 workflows, 5 files)" "--from names it" "$S" list --from acme/oldkit --project "$P"
t 0 "(5 workflows, 5 files)" "--from takes a folder" "$S" list --from "$T/hub/acme/oldkit.git" --project "$P"
w "$P/.kit.json" '{ "upstream": "acme/oldkit", "ref": "v1" }'
t 0 "acme/oldkit, named in .kit.json" "the project's own note is read" "$S" list --project "$P"
t 0 "Codex's own copies of 5 of these" "Codex's copies are reported" "$S" list --project "$P"
t 0 "sync-upstream can copy the removed commands back" "and the one to watch" "$S" list --project "$P"
codex="$(snap "$P" | grep '^\./\.agents')"; "$S" remove --plan "$(id)" --project "$P" >/dev/null
not "the commands are gone" test -e "$P/.claude/commands"; [ "$codex" = "$(snap "$P" | grep '^\./\.agents')" ] && ok || no "Codex's copies changed"
older; w "$P/.kit.json" '{"upstream": "acme/gone"}'; t 0 "could not be read, so not compared" "a dead upstream is only reported" "$S" list --project "$P"
t 3 "could not read acme/gone" "a dead --from stops" "$S" list --from acme/gone --project "$P"
t 0 "(5 workflows, 5 files)" "a repository written with .git at the end" "$S" list --from acme/oldkit.git --project "$P"
}

# another tool may have been set up to read the copies
tools() {
fresh main; lacks "ANOTHER TOOL" "no other tool" "$S" list --project "$P"
w "$P/.agents/skills.json" '{ "entries": [{ "path": ".claude/skills" }] }'
t 0 ".agents/skills.json:1:" "a tool pointed at the copies is reported" "$S" list --project "$P"
# a link to one copy keeps it; a link to the whole folder is for the user to decide
fresh main; mkdir -p "$P/.codex/skills"; ln -s ../../.claude/skills/start "$P/.codex/skills/start"
t 0 "a link in .codex/ leads to it" "a linked copy is kept" "$S" list --project "$P"
"$S" remove --plan "$(id)" --project "$P" >/dev/null; yes "and still works after the move" test -f "$P/.codex/skills/start/SKILL.md"; not "while the others go" test -e "$P/.claude/skills/review"
fresh main; mkdir "$P/.agents"; ln -s ../.claude/skills "$P/.agents/skills"
t 0 ".agents/skills is a link to .claude/skills" "a link to the whole folder is reported" "$S" list --project "$P"
lacks "own copies" "and is not called Codex's own copies" "$S" list --project "$P"
fresh main; ln -s .claude "$P/.agents"; t 0 ".agents is a link to .claude" "so is a link to .claude itself" "$S" list --project "$P"
fresh main; w "$P/.claude/settings.json" '{ "hooks": { "Stop": [{ "command": "bash .claude/skills/review/scripts/run" }] } }'
t 0 ".claude/settings.json:1:bash .claude/skills/review/scripts/run" "a hook that runs a copy is reported" "$S" list --project "$P"
w "$P/.claude/settings.json" '{"env":{"KEY":"hunter2"},"permissions":{"allow":["Bash(.claude/skills/review/scripts/run:*)"]}}'
lacks "hunter2" "nothing else on a settings line is printed" "$S" list --project "$P"
fresh main; w "$P/memory-bank/decisionLog.md" 'Copies stay in `.claude/skills/` (user).'; w "$P/.gitignore" 'memory-bank/'
t 0 "memory-bank/decisionLog.md:1:" "a decision in a bank Git ignores is reported" "$S" list --project "$P"
}

# where to write: the instruction file Claude Code loads. Each answer is what Claude Code 2.1.358 itself lists under /context.
reads() {
local skips='Claude Code skips AGENTS.md here, because CLAUDE.md does not import it' how='claude plugin install kitbag@kitbag' cases='' n=0 line name
export HOME="$T/reads"; mkdir -p "$HOME/.claude"; echo 'my own rules' > "$HOME/.claude/CLAUDE.md"   # above every project here, and never counts
new()  { P="$HOME/$1"; mkdir -p "$P/docs" "$P/.claude"; git init -q "$P"; w "$P/AGENTS.md" '# Agents'; [ $# -lt 2 ] || printf '# Project\n\n%b\n' "$2" > "$P/CLAUDE.md"; cases="$cases $1"; }
want() { local got; got="$(sed -n 's/^WRITE IN: //p' "$HOME/$1.out")"; [ "$got" = "$2" ] && ok || no "where to write, $1: ${3:-}" "wanted: $2"$'\n'"got:    $got"; }
while IFS= read -r line; do n=$((n + 1)); new "yes$n" "$line"; done << 'END'
@AGENTS.md
@./AGENTS.md
@~/yes3/AGENTS.md
Rules are in @AGENTS.md for everyone.
Rules are in @AGENTS.md.
See @AGENTS.md, then go.
- Rules: @AGENTS.md
**@AGENTS.md**
> @AGENTS.md
@AGENTS.md#rules
```sh\nls\n```\n\n@AGENTS.md
<!-- a\nb -->\n@AGENTS.md
END
n=0; while IFS= read -r line; do n=$((n + 1)); new "no$n" "$line"; done << 'END'
See `AGENTS.md`.
Read AGENTS.md at the start of every session.
Rules (@AGENTS.md) apply.
mail me@AGENTS.md now
Use `@AGENTS.md` some day.
Use ``@AGENTS.md`` some day.
```\n@AGENTS.md\n```
````\n```\n@AGENTS.md\n```\n````
~~~\n@AGENTS.md\n~~~
<!-- @AGENTS.md -->
<!-- a\n@AGENTS.md\n-->
    @AGENTS.md
@nowhere.md
END
new alone; new nested '@docs/more.md'; w "$P/docs/more.md" '@../AGENTS.md'
new fourhops '@a.md'; w "$P/a.md" '@b.md'; w "$P/b.md" '@c.md'; w "$P/c.md" '@AGENTS.md'
new fivehops '@a.md'; w "$P/a.md" '@b.md'; w "$P/b.md" '@c.md'; w "$P/c.md" '@d.md'; w "$P/d.md" '@AGENTS.md'
new circle '@a.md'; w "$P/a.md" '@CLAUDE.md'
new inner; w "$P/.claude/CLAUDE.md" '# Project'; new innerimport; w "$P/.claude/CLAUDE.md" '@../AGENTS.md'; new second plain; w "$P/.claude/CLAUDE.md" '@../AGENTS.md'
new personal; w "$P/CLAUDE.local.md" 'mine'; new personalimport; w "$P/CLAUDE.local.md" '@AGENTS.md'; new onlyhere plain; w "$P/CLAUDE.local.md" '@AGENTS.md'
new link; ln -s AGENTS.md "$P/CLAUDE.md"; new reversed; rm "$P/AGENTS.md"; w "$P/CLAUDE.md" '# Project'; ln -s CLAUDE.md "$P/AGENTS.md"
new linked; w "$P/docs/c.md" '@../AGENTS.md'; ln -s docs/c.md "$P/CLAUDE.md"; new linkedwrong; w "$P/docs/c.md" '@AGENTS.md'; ln -s docs/c.md "$P/CLAUDE.md"
new outside; w "$T/reads.md" 'elsewhere'; ln -s "$T/reads.md" "$P/CLAUDE.md"
new empty; : > "$P/CLAUDE.md"; new blank; printf '\n \n' > "$P/CLAUDE.md"; new comment; w "$P/CLAUDE.md" '<!-- note -->'
new claudeonly '# Project'; rm "$P/AGENTS.md"; new localonly; rm "$P/AGENTS.md"; w "$P/CLAUDE.local.md" 'mine'; new nothing; rm "$P/AGENTS.md"
w "$HOME/above/CLAUDE.md" 'the folder above'; new above/project; new above/import '@AGENTS.md'
n=0; for name in $cases; do "$S" list --project "$HOME/$name" > "$HOME/$name.out" 2>&1 & n=$((n + 1)); [ $((n % 6)) != 0 ] || wait; done; wait
for name in $cases; do case "$name" in yes*) want "$name" AGENTS.md "$(tail -1 "$HOME/$name/CLAUDE.md")" ;; no[0-9]*) want "$name" "CLAUDE.md. $skips" "$(tail -1 "$HOME/$name/CLAUDE.md")" ;; esac; done
for name in alone nested fourhops innerimport second personalimport link linked above/import; do want "$name" AGENTS.md "it is loaded"; done
for name in fivehops circle onlyhere; do want "$name" "CLAUDE.md. $skips" "it is not loaded for everyone"; done
for name in empty blank comment; do want "$name" AGENTS.md "text in an empty CLAUDE.md would start hiding AGENTS.md"; done
want inner ".claude/CLAUDE.md. ${skips/because CLAUDE.md/because .claude/CLAUDE.md}"; want linkedwrong "docs/c.md. $skips"
want personal "AGENTS.md, which Claude Code skips on this computer because of CLAUDE.local.md" "a personal file gets nothing"
want outside "AGENTS.md, which Claude Code skips here because of CLAUDE.md, a link to a file outside this project"
want above/project "AGENTS.md, which Claude Code skips here because of $HOME/above/CLAUDE.md"
want reversed CLAUDE.md; want claudeonly CLAUDE.md; want localonly CLAUDE.local.md; want nothing '' "no instruction file, so nowhere to write"

# the mistake this is for: the install line in a file Claude never sees
fresh main; w "$P/CLAUDE.md" $'# Project\nBuild with make.\nOther agents: see `AGENTS.md`.'
t 0 'CLAUDE.md:3:Other agents: see `AGENTS.md`.' "what CLAUDE.md says about AGENTS.md is shown" "$S" list --project "$P"
w "$P/AGENTS.md" $'# Project\n## Kitbag workflows\n'"$how"
t 0 "INSTALL LINE MISSING" "an install line only in a file Claude Code skips does not count" "$S" list --project "$P"
"$S" remove --plan "$(id)" --project "$P" >/dev/null; t 0 "INSTALL LINE MISSING" "nor after the move, when the last check looks" "$S" list --project "$P"
printf '\n## Kitbag workflows\n%s\n' "$how" >> "$P/CLAUDE.md"; w "$P/AGENTS.md" $'# Project\n## Kitbag workflows\n`start` opens.'
lacks "INSTALL LINE" "in the file it loads it does" "$S" list --project "$P"; lacks "WRITE IN" "and nothing is left to write" "$S" list --project "$P"; lacks "AGENTS.md:2:" "nor to fix in the other file" "$S" list --project "$P"
}

# files Git does not track are backed up too
untracked() {
fresh main; printf '.claude/\n' > "$P/.gitignore"; git -C "$P" rm -rq --cached .claude; (cd "$P" && save untrack); before="$(snap "$P")"
t 0 "GIT: 0 of the" "it says Git does not have them" "$S" list --project "$P"
"$S" remove --plan "$(id)" --project "$P" >/dev/null; not "gone from the project" test -e "$P/.claude"
cp -pR "$(ls -d "$P"/.git/kitbag-moved/*)/." "$P/"; [ "$before" = "$(snap "$P")" ] && ok || no "undo of untracked files"
}

# where it must refuse
refusals() {
fresh main; before="$(snap "$P")"; i="$(id)"; chmod 555 "$P/.claude/skills/review"
t 3 "Nothing was changed" "a folder it may not write to stops it before it starts" "$S" remove --plan "$i" --project "$P"; [ "$before" = "$(snap "$P")" ] && ok || no "it removed some files first"; chmod 755 "$P/.claude/skills/review"
if command -v chflags >/dev/null; then   # macOS only: a locked file passes every check and still cannot be removed
  fresh main; before="$(snap "$P")"; i="$(id)"; chflags uchg "$P/.claude/skills/start/SKILL.md"; "$S" remove --plan "$i" --project "$P" > "$T/half" 2> "$T/half.err"; rc=$?
  yes "a removal that stops partway says so with its own exit code" test "$rc" = 4; yes "after printing how to undo it" grep -q '^UNDO: ' "$T/half"; yes "and what happened" grep -q '1 of 6 files could not be removed' "$T/half.err"
  chflags nouchg "$P/.claude/skills/start/SKILL.md"; sed -n 's/^UNDO: //p' "$T/half" | bash; [ "$before" = "$(snap "$P")" ] && ok || no "undo after a partial removal"
fi
fresh main; i="$(id)"; printf 'late\n' >> "$P/.claude/skills/start/SKILL.md"; before="$(snap "$P")"
t 3 "Run list again" "a file edited after the plan" "$S" remove --plan "$i" --project "$P"; [ "$before" = "$(snap "$P")" ] && ok || no "it changed something"
fresh main; before="$(snap "$P")"; t 3 "Nothing was changed" "no network" env KITBAG_REPO="$T/nowhere" "$S" list --project "$P"; [ "$before" = "$(snap "$P")" ] && ok || no "it changed something"
fresh main; mv "$P/.claude/skills" "$T/elsewhere"; ln -s "$T/elsewhere" "$P/.claude/skills"; t 3 "symbolic link" "a linked skills folder" "$S" list --project "$P"
fresh main; mv "$P/.claude/skills/start" "$T/linked"; ln -s "$T/linked" "$P/.claude/skills/start"; t 0 "a link to files elsewhere" "a linked workflow is kept" "$S" list --project "$P"
"$S" remove --plan "$(id)" --project "$P" >/dev/null; yes "the link survives" test -L "$P/.claude/skills/start"; yes "and so does its target" test -f "$T/linked/SKILL.md"
mkdir -p "$T/plain/.claude/skills/start"; t 3 "not in a Git repository" "no Git" "$S" list --project "$T/plain"
fresh main; mkdir -p "$P/.claude/skills/setup/scripts"; cp "$S" "$P/.claude/skills/setup/scripts/"; t 3 "itself one of the copies" "run from a copy" "$P/.claude/skills/setup/scripts/old-copies" list --project "$P"
t 2 "unknown option" "a wrong option" "$S" list --force --project "$P"; t 2 "unknown command" "a wrong command" "$S" wipe; t 0 "Exit codes" "help" "$S" help
}

# other layouts
layouts() {
fresh main; git -C "$P" worktree add -q "$P-tree" -b side; P="$P-tree"; "$S" remove --plan "$(id)" --project "$P" >/dev/null; yes "a linked worktree keeps its backup with the repository" ls "${P%-tree}/.git/kitbag-moved"
Q="$T/mono"; git init -q -b main "$Q"; mkdir -p "$Q/app/.claude"; git -C "$T/pub" archive main skills | tar -x -C "$Q/app/.claude"; P="$Q/app"; "$S" remove --plan "$(id)" --project "$P" >/dev/null; not "a project in a subfolder" test -e "$P/.claude"
P="$T/odd \$HOME \"q\" it's"; mkdir -p "$P/.claude"; git init -q -b main "$P"; git -C "$T/pub" archive main skills | tar -x -C "$P/.claude"; before="$(snap "$P")"
"$S" remove --plan "$(id)" --project "$P" | sed -n 's/^UNDO: //p' > "$T/undo.sh"; not "gone from a project with an odd path" test -e "$P/.claude"; bash "$T/undo.sh"
[ "$before" = "$(snap "$P")" ] && ok || no "the printed undo command does not work for an odd path" "$(cat "$T/undo.sh")"
fresh main; mkdir -p "$P/apps/web"; t 0 "The top of the repository has some: run this in $P" "started in a subfolder" "$S" list --project "$P/apps/web"
w "$P/apps/web/AGENTS.md" 'Use `/start`.'; lacks "INSTRUCTION FILES" "a subfolder is not asked to change its instructions" "$S" list --project "$P/apps/web"; lacks "INSTALL LINE" "nor to add an install line" "$S" list --project "$P/apps/web"
fresh main; w "$P/.claude/settings.json" '{}'; "$S" remove --plan "$(id)" --project "$P" >/dev/null; yes "settings stay" test -f "$P/.claude/settings.json"
fresh main; touch "$P/.claude/skills/start/.DS_Store"; "$S" remove --plan "$(id)" --project "$P" >/dev/null; not "Finder files do not hold a folder open" test -e "$P/.claude/skills/start"
}

# The groups do not depend on each other, so they run side by side.
for g in plain edits own keeps oldkit tools reads untracked refusals layouts; do ( "$g" > "$T/out.$g" 2>&1; echo "$pass $fail" > "$T/n.$g" ) & done; wait
for g in plain edits own keeps oldkit tools reads untracked refusals layouts; do
  grep -v '^Preparing\|^HEAD is' "$T/out.$g"; read -r p f < "$T/n.$g" || { p=0; f=1; echo "FAIL: group $g did not finish"; }; pass=$((pass + p)); fail=$((fail + f))
done
printf 'passed %s, failed %s\n' "$pass" "$fail"; [ "$fail" = 0 ]
