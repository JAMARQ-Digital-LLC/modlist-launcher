# Modlist Launcher: MO2 launch tracking, script-extender loaders, INI UTF-8 and process checks (Feature session brief)

Status: carded 2026-11-29 as Next Up item G in `ml-project-state.md`, from the 2026-11 second-opinion audit (credit job 44, 12 confirmed findings at `4cc58d0`). Not started.

**Title line:**

```
win: Modlist Launcher — MO2 launch tracking, script-extender loaders, INI UTF-8 and process checks
```

**Paste as the first message:**

```
Keep `--steam` and `Games::update` tracking active through script-extender loaders (`skse64_loader.exe`/`f4se_loader.exe`), stop treating `ERROR_ACCESS_DENIED` in `OpenProcess` as process exit, reassemble UTF-8 and cap `\x` hex escapes to 4 digits in `ini.rs`, and add separator boundaries in `mo2.rs`.

Read first: ml-project-state.md (Next Up G), CONTRIBUTING.md, SECURITY.md, and the files named below.

Facts, checked 2026-11-29 by reading origin/main at 4cc58d0 (2026-11 second-opinion audit, credit job 44; all confirmed; no fix made):
- [high] `crates/app/src/headless.rs:420` — crates/app/src/headless.rs:420-456 tracks only e.binary and never waits on child (ModOrganizer.exe) after e.binary exits or 300s elapses, so short-lived script-extender loaders (skse64_loader.exe, f4se_loader.exe) cause --steam to exit mid-session.
- [medium] `crates/app/src/launching.rs:21` — crates/app/src/launching.rs:21-24 returns e.binary directly; when Play targets a script-extender loader, Games::update (gui/mod.rs:72), launch (launching.rs:65), and settle_game (headless.rs:171) see GameState::NotRunning once the loader hands off to the game.
- [medium] `crates/app/src/headless.rs:445` — crates/app/src/headless.rs:445-453 skips child.try_wait() when mo2_was_open is true and never checks whether the already-open MO2 exited, causing --steam to sleep for the full 300s timeout if the game never starts.
- [medium] `crates/app/src/platform/processes.rs:67` — `crates/app/src/platform/processes.rs:67` returns `true` on any `OpenProcess(PROCESS_SYNCHRONIZE, ...)` failure, conflating `ERROR_ACCESS_DENIED` on elevated or anti-cheat-protected games with process exit and causing `wait_while_busy` (`crates/app/src/headless.rs:231`) and Steam wait loops (`crates/app/src/headless.rs:466`) to proceed prematurely.
- [medium] `crates/core/src/ini.rs:112` — crates/core/src/ini.rs:111-114 strips @ByteArray(...) without reassembling Latin-1/\xHH byte escapes into UTF-8, turning non-ASCII MO2 gamePath and selected_profile values into mojibake.
- [medium] `crates/core/src/ini.rs:88` — crates/core/src/ini.rs:86-95 consumes all consecutive ASCII hex digits after \x instead of capping at 4 like Qt QSettings, absorbing following [0-9a-fA-F] characters into the codepoint or dropping the sequence.
- [low] `crates/app/src/headless.rs:56` — crates/app/src/headless.rs:1-475 has no unit tests covering restore_steam (line 56) or wait_for_session (line 414).
- [low] `crates/app/src/gui/actions.rs:138` — crates/app/src/gui/actions.rs (end_stuck_mo2 at line 138) and crates/app/src/gui/mod.rs (Games::update at line 64) have no unit tests.
- [low] `crates/app/src/platform/processes.rs:76` — `crates/app/src/platform/processes.rs:76-80` terminates `pid` without verifying `QueryFullProcessImageNameW` on the opened handle or checking `check_scratch_path`.
- [low] `crates/app/src/platform/processes.rs:80` — `crates/app/src/platform/processes.rs:76-86` (`processes::end`) is not exercised by any test in `crates/app/src/platform/tests.rs`.
- [low] `crates/app/src/platform/launch.rs:32` — `crates/app/src/platform/launch.rs:32-42` (`launch::early_exit`) has no test coverage in `crates/app/src/platform/tests.rs`.
- [low] `crates/core/src/mo2.rs:77` — crates/core/src/mo2.rs:77 checks normalize(&e.binary).starts_with(&normalize(game)) without a path separator boundary (paths.rs:14 strips trailing '\'), so sibling folders sharing a prefix with game_path match.

Build:
1. Fix each confirmed defect above with the smallest root-cause change that keeps Modlist Launcher's invariants intact.
2. Add targeted unit tests in scratch mode covering every fixed path.

Done when: all confirmed items above are fixed and tested, fmt/clippy `-D warnings`/`cargo test --workspace`/smoke scripts pass, and the PR is open from your own worktree. Note: if `theme.slint` changes, coordinate with Vaexil Mod Manager and Keeplight. Remove item G from `## Next Up` in ml-project-state.md and update the plan page before finishing.
```
