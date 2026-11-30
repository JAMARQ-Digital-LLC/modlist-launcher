# Modlist Launcher: Scratch containment, shell open safety and config path hardening (Feature session brief)

Status: carded 2026-11-29 as Next Up item E in `ml-project-state.md`, from the 2026-11 second-opinion audit (credit job 44, 10 confirmed findings at `4cc58d0`). Not started.

**Title line:**

```
win: Modlist Launcher — Scratch containment, shell open safety and config path hardening
```

**Paste as the first message:**

```
Reject ancestor `MODLIST_LAUNCHER_DATA_DIR` and uncollapsed `..` escapes in `scratch.rs`, resolve real folders even when `LOCALAPPDATA`/`APPDATA` are cleared, guard `explorer.exe` in `platform/shell.rs` with `check_scratch_path` + `is_dir()` + `,`/`=` quoting + reserved DOS names, and guard `config.rs` CurDir paths.

Read first: ml-project-state.md (Next Up E), CONTRIBUTING.md, SECURITY.md, and the files named below.

Facts, checked 2026-11-29 by reading origin/main at 4cc58d0 (2026-11 second-opinion audit, credit job 44; all confirmed; no fix made):
- [high] `crates/core/src/scratch.rs:115` — crates/core/src/scratch.rs:115 only checks is_within(dir, r) and never is_within(r, dir), so an ancestor MODLIST_LAUNCHER_DATA_DIR (e.g. %LOCALAPPDATA% or C:\) is accepted and added to scratch_roots at line 153, defeating scratch containment.
- [high] `crates/core/src/scratch.rs:192` — crates/core/src/scratch.rs:192-198 aborts canonicalization when cur.file_name() returns None on '..' components and returns the raw uncollapsed path; paths::normalize does not collapse '..', so is_within at line 174 approves '..' escapes out of scratch_roots.
- [medium] `crates/app/src/platform/shell.rs:137` — `crates/app/src/platform/shell.rs:137-139` passes `path` straight to `explorer.exe` without `check_scratch_path` or `path.is_dir()`, so a file path in `working_directory` (`crates/app/src/gui/actions.rs:57`) will be executed by Explorer and scratch mode's process-spawn guard is bypassed.
- [medium] `crates/core/src/scratch.rs:99` — crates/core/src/scratch.rs:99-111 derives release_dir/dev_dir from LOCALAPPDATA (falling back to env.temp) and omits APPDATA when unset, so a cleared-env scratch runner misses the real user folders.
- [low] `crates/app/src/platform/shell.rs:138` — `crates/app/src/platform/shell.rs:138` passes `path` via `Command::new("explorer.exe").arg(path)`, leaving paths without spaces unquoted so `explorer.exe` splits on `,` or `=`.
- [low] `crates/app/src/platform/shell.rs:67` — `crates/app/src/platform/shell.rs:67-72` does not reject Windows reserved DOS device names (`CON`, `PRN`, `AUX`, `NUL`, `COM1`-`COM9`, `LPT1`-`LPT9`) in `sanitize_file_name`.
- [low] `crates/core/src/config.rs:203` — crates/core/src/config.rs:203-207 accepts CurDir-only paths like '.', causing target.with_extension(...) in write_atomic (line 215) and append_line (line 236) to target the parent directory.
- [low] `crates/core/src/scratch.rs:124` — crates/core/src/scratch.rs:124 allows MODLIST_LAUNCHER_DATA_DIR to point at the release folder in dev builds when scratch is false, inconsistent with MODLIST_LAUNCHER_STEAM (line 144) and CONTRIBUTING.md:21.
- [low] `crates/core/src/scratch.rs:174` — crates/core/src/scratch.rs:202-345 has no tests exercising is_within/resolved against real symlinks, junctions, 8.3 short names, or '..' traversal.
- [low] `crates/core/src/config.rs:286` — crates/core/src/config.rs:340-481 has no unit tests covering the writable: false paths on non-NotFound read error (line 286) or failed corrupt-file rename (lines 315-320).

Build:
1. Fix each confirmed defect above with the smallest root-cause change that keeps Modlist Launcher's invariants intact.
2. Add targeted unit tests in scratch mode covering every fixed path.

Done when: all confirmed items above are fixed and tested, fmt/clippy `-D warnings`/`cargo test --workspace`/smoke scripts pass, and the PR is open from your own worktree. Note: if `theme.slint` changes, coordinate with Vaexil Mod Manager and Keeplight. Remove item E from `## Next Up` in ml-project-state.md and update the plan page before finishing.
```
