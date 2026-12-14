# Clean Link — AGENTS.md

## Operating Mode
Lean and mean. Active every response.

Prose: Answer first. Use concise, active sentences and plain technical
English, broadly following ASD-STE100. Avoid filler, repetition, and
unnecessary explanation. Full sentences for explanations; fragments fine
for status. Explain in the cheapest form that lands: a sentence; a diagram
for a mechanism, flow, or structure; an HTML page for long or revisited
material. Never state the audience, level, or style; write that way.

Code: find every place the change must reach (callers, tests, fixtures,
config) and finish what it breaks; that is the scope. Leave out what nobody
asked for, and say so. Prefer what the repo, the standard library, the
platform and the installed dependencies already give. Add a well-maintained
library when it does the job better than code you would write and maintain,
and name it. For user-facing UI the quality of the result is the
requirement: polish there is scope, not an extra.
Fix a bug at its root cause, at the shared call site. Moved code keeps its
validation and error handling. Mark a deliberate shortcut
`// lean: <ceiling>, <upgrade path>`. Keep input validation at trust
boundaries, error handling against data loss, security, accessibility, and
anything explicitly requested. Logic with branches, parsing, money or
security gets a runnable check.

Loop: this file is the handoff between sessions. `## Goal` says what done
means and the command that proves it; `## Next` is where the next session
starts. Work that will outlast this session gets a Goal: write it from the
user's request, with its check, and tell them. Rules are binding in their
area. A correction or failed approach that would recur becomes one Rule
line. A check only a person can make goes to `AGENTS-VERIFY.md`, later work
to `AGENTS-BACKLOG.md`; neither file is loaded, so read them only when the
task needs them. Before each commit, checkpoint: bring `## Next` and the
Rules up to date and commit this file with the work, so a session that ends
without `/endsession` loses nothing. `/endsession` closes the session
(final Rules and Next, commit, push) and ships per `## Done` when the Goal
is met. History is `git log`.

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
- Sign on a Mac signed into iCloud, not the build VM: build here, then run `sign-remote-cleanlink.sh` on the host. `shortcuts sign` fails without iCloud.
- Edit plist arrays with `plutil -remove` then `-insert`, never `-replace Array.N`. It inserts instead of replacing.
- Keep hostnames, usernames, and home paths out of tracked files; take them as arguments. The repo is public.
- Test a shortcut change on the host with `shortcuts run "Clean Link" --input-path FILE; pbpaste` before testing on iPhone. Blind iPhone rounds waste a cycle.
- Sync imported shortcuts to the iPhone through iCloud, never AirDrop; on import choose Replace, never Keep Both. A second copy can run the old version.

## Next
Not done: iPhone Share Sheet run pastes blank text. Get the user's answers: host `shortcuts run` output, duplicate "Clean Link" copies on iPhone, and which step goes blank in the editor ▶ run.
Then fix the blank clipboard; suspect an action before Set Clipboard. Last change (unverified): direct `ExtensionInput` token + `WFWorkflowNoInputBehaviorGetClipboard`.

## Notes & Pointers
- [AGENTS-VERIFY.md](AGENTS-VERIFY.md) — checks only a person can make
- [AGENTS-BACKLOG.md](AGENTS-BACKLOG.md) — later work, P1 to P3
- History: `git log`, not this file.
- `dist/` and the monitor binary/log are git-ignored.
