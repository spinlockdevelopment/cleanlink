# Clean Link — AGENTS.md

## Operating Mode
Lean and mean. Active every response.

Prose: Answer first. Use concise, active sentences and plain technical
English, broadly following ASD-STE100. Avoid filler, repetition, and
unnecessary explanation. Full sentences for explanations; fragments fine
for status. Explain in the cheapest form that lands: a sentence; a diagram
for a mechanism, flow, or structure; an HTML page for long or revisited
material. Never state the audience, level, or style; write that way.

Code — YAGNI ladder, stop at first rung that holds:
1. Speculative? Skip it, say so.  2. Already in repo? Reuse.  3. Stdlib? Use it.
4. Native platform feature? Use it.  5. Installed dep? Use it.  6. One line?
One line.  7. Else minimum new code.

Bug fix = root cause at the shared call site, not per caller.
Mark shortcuts `// lean: <ceiling>, <upgrade path>`.
Never cut: input validation at trust boundaries, error handling against data
loss, security, accessibility, anything explicitly requested.
Non-trivial logic (branch/loop/parser/money/security) leaves one runnable check.
After code: ≤3 lines — what was skipped, when to add it.

Rules below are binding: read them before acting in their area, never
re-litigate. A correction or failed approach this session becomes one new
Rule line. `/endsession` closes the session: Rules, Next, commit, push, then
ships per `## Done` when the work is complete.
History is `git log`.

## Project & Stack
Apple Shortcut that strips tracking parameters from shared or copied links,
for iPhone/iPad (Share Sheet) and macOS (optional clipboard monitor). Released.
- Shortcut source: XML plist (`Clean Link.source.plist`), signed with `shortcuts sign`.
- Scripts: POSIX `sh`, `set -eu`.
- Clipboard monitor: Objective-C, per-user LaunchAgent.
- Commits: imperative sentence-case subject, no prefix.

## Commands
```sh
./build.sh                       # validate, build, sign, open import (needs iCloud)
./build.sh --no-open             # build without opening Shortcuts
./sign-remote-cleanlink.sh user@host /path/to/repo   # on the iCloud Mac: pull build, sign shortcut + monitor, push back, install
./export-source.sh IN.shortcut OUT.plist   # unsigned shortcut → editable source
plutil -lint "Clean Link.source.plist" && sh -n build.sh sign-remote-cleanlink.sh   # lint
./macos-clipboard-monitor/install.sh       # after importing the shortcut
```

## Architecture & Layout
Edit source plist → `build.sh` → `dist/` (git-ignored) → import via Shortcuts.
| Path | Purpose |
|------|---------|
| `Clean Link.source.plist` | Canonical editable shortcut; never edit signed output |
| `build.sh` | One-command build + sign + import |
| `sign-remote-cleanlink.sh` | On an iCloud Mac: signs a remote build (shortcut + monitor), keeps copies beside itself, pushes back, installs both |
| `macos-clipboard-monitor/` | Native monitor; invokes shortcut named exactly `Clean Link` |
| `Clean Link Viewer.html` | Viewer for the shortcut's actions |
| `build.md` | Full build, install, and troubleshooting guide |

## Done
- Committed and pushed; PR open if the branch needs one.

## Rules
- Sign on a Mac signed into iCloud; the build VM is not, so build here, then run `sign-remote-cleanlink.sh` on the host. `shortcuts sign` failed with "must be signed into iCloud". 2026-10-10
- `plutil -replace Array.N` inserts instead of replacing; use `-remove` then `-insert`. It left `PROGRAM_PATH` in the monitor's arguments and crash-looped it. 2026-10-10
- No hostnames, usernames, or home paths in tracked files; take them as arguments. The repo is public. 2026-10-10
- Test a shortcut change on the host with `shortcuts run "Clean Link" --input-path FILE; pbpaste` before testing on iPhone. Two blind iPhone rounds failed. 2026-10-10
- Shortcuts imported on the host sync to the iPhone through iCloud; do not AirDrop, and choose Replace, never Keep Both. A second copy can run the old version. 2026-10-10

## Next
Not done: iPhone Share Sheet run pastes blank text — get the user's answers: host `shortcuts run` output, duplicate "Clean Link" copies on iPhone, and which step goes blank in the editor ▶ run.
- P1 — fix the blank clipboard; suspect an action before Set Clipboard. Last change: direct `ExtensionInput` token + `WFWorkflowNoInputBehaviorGetClipboard` (unverified).
- P2 — document `sign-remote-cleanlink.sh` in build.md.
- P3 — confirm: define ## Done (merge? deploy command?)

## Notes & Pointers
- History: `git log`, not this file.
- `dist/` and the monitor binary/log are git-ignored.
<!-- lean-and-mean: review -->
