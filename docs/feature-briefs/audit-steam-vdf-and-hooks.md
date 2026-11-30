# Modlist Launcher: Steam VDF case/nesting fixes and hook restore orchestration (Feature session brief)

Status: carded 2026-11-29 as Next Up item F in `ml-project-state.md`, from the 2026-11 second-opinion audit (credit job 44, 11 confirmed findings at `4cc58d0`). Not started.

**Title line:**

```
win: Modlist Launcher — Steam VDF case/nesting fixes and hook restore orchestration
```

**Paste as the first message:**

```
Prefer exact-case keys and backtrack duplicate sections in `vdf.rs`, bound `insert_at` against `*open` in `launch_options.rs`, clear competing modlist hooks on the same `(account_id, app_id)` in `gui/steam.rs`, compute orphans after restoring hooked entries in `headless.rs`, check `save_or_report()` return, and report rollback errors.

Read first: ml-project-state.md (Next Up F), CONTRIBUTING.md, SECURITY.md, and the files named below.

Facts, checked 2026-11-29 by reading origin/main at 4cc58d0 (2026-11 second-opinion audit, credit job 44; all confirmed; no fix made):
- [high] `crates/app/src/gui/steam.rs:224` — crates/app/src/gui/steam.rs:186-233 only clears the current modlist's prior hook, not another modlist hooked to the same (account_id, app_id), storing the first modlist's wrapper as previous_launch_options; crates/app/src/headless.rs:66 also computes orphans before restoring hooked entries, so uninstall can leave a dangling wrapper.
- [high] `crates/core/src/steam/vdf.rs:36` — crates/core/src/steam/vdf.rs:36-41 uses the first eq_ignore_ascii_case match in Value::get without preferring exact-case keys or backtracking across duplicate sibling sections in Value::path, hitting wrong subtrees when Steam's localconfig.vdf has both software/Software or Apps/apps.
- [medium] `crates/app/src/gui/steam.rs:237` — crates/app/src/gui/steam.rs:237,257 ignore the bool return of save_or_report() after writing localconfig.vdf, leaving VDF modified without rollback while the modal sheet reports Done. and the save error goes to the obscured main banner.
- [medium] `crates/core/src/steam/launch_options.rs:93` — crates/core/src/steam/launch_options.rs:93,106 compute insert_at via text[..*close].rfind('\n') without bounding against *open, so single-line '{ }' blocks splice before '{' and break VDF syntax.
- [low] `crates/app/src/gui/steam.rs:172` — crates/app/src/gui/steam.rs:1-268 has no unit tests covering steam_apply or steam_restore orchestration.
- [low] `crates/app/src/headless.rs:91` — crates/app/src/headless.rs:91-100 breaks out of both loops immediately after the first Skip while Steam is running, omitting all remaining hooked modlists and orphans from the final warning dialog.
- [low] `crates/app/src/platform/steam.rs:43` — `crates/app/src/platform/steam.rs:43-45` checks for any `steam.exe` across the machine-wide `CreateToolhelp32Snapshot` without filtering by user session or fake-Steam folder.
- [low] `crates/app/src/steam_hooks.rs:207` — `crates/app/src/steam_hooks.rs:116-119` (`restore_orphan`) and `steam_hooks.rs:206-209` (`restore`) discard rollback `write` errors with `let _ = write(...)` while claiming the original file was put back without naming the backup path.
- [low] `crates/app/src/steam_hooks.rs:206` — `crates/app/src/steam_hooks.rs:214-351` has no unit tests exercising the backup-failure abort path or read-back verification rollback path in `restore` and `restore_orphan`.
- [low] `crates/core/src/steam/vdf.rs:171` — crates/core/src/steam/vdf.rs:95-96 unescapes \n and \t, but vdf::escape at lines 171-173 only escapes \\ and \", emitting raw control characters if LaunchOptions contained escaped newlines or tabs.
- [low] `crates/core/src/steam/launch_options.rs:91` — crates/core/src/steam/launch_options.rs:137-254 only tests against SAMPLE where apps and 292030 already have children, leaving the empty-object branches at lines 91 and 104 untested.

Build:
1. Fix each confirmed defect above with the smallest root-cause change that keeps Modlist Launcher's invariants intact.
2. Add targeted unit tests in scratch mode covering every fixed path.

Done when: all confirmed items above are fixed and tested, fmt/clippy `-D warnings`/`cargo test --workspace`/smoke scripts pass, and the PR is open from your own worktree. Note: if `theme.slint` changes, coordinate with Vaexil Mod Manager and Keeplight. Remove item F from `## Next Up` in ml-project-state.md and update the plan page before finishing.
```
