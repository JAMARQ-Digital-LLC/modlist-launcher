# Modlist Launcher: Installer privileges, package zip disposal and PowerShell 5.1 smoke fix (Feature session brief)

Status: carded 2026-11-29 as Next Up item I in `ml-project-state.md`, from the 2026-11 second-opinion audit (credit job 44, 3 confirmed findings at `4cc58d0`). Not started.

**Title line:**

```
win: Modlist Launcher — Installer privileges, package zip disposal and PowerShell 5.1 smoke fix
```

**Paste as the first message:**

```
Remove `PrivilegesRequiredOverridesAllowed=dialog` from `packaging/installer.iss` so uninstall never elevates into the wrong profile, dispose `ZipFile::OpenRead` in `scripts/package.ps1`, and replace PowerShell 7 `3L` with `[int64]3` in `scripts/smoke-arrow-keys.ps1`.

Read first: ml-project-state.md (Next Up I), CONTRIBUTING.md, SECURITY.md, and the files named below.

Facts, checked 2026-11-29 by reading origin/main at 4cc58d0 (2026-11 second-opinion audit, credit job 44; all confirmed; no fix made):
- [medium] `packaging/installer.iss:33` — packaging/installer.iss:33 sets PrivilegesRequiredOverridesAllowed=dialog, contradicting packaging/installer.iss:1, README.md:39, and SECURITY.md:3, and allowing UAC elevation that can run [UninstallRun] --restore-steam under the wrong user profile.
- [low] `scripts/smoke-arrow-keys.ps1:79` — scripts/smoke-arrow-keys.ps1:79 uses the PowerShell 7 literal 3L, which is a syntax error in Windows PowerShell 5.1 (should be [int64]3).
- [low] `scripts/package.ps1:79` — scripts/package.ps1:79 calls [System.IO.Compression.ZipFile]::OpenRead($zip) without disposing the returned ZipArchive, leaking a file handle that can block Remove-Item at line 74 on a rerun in the same session.

Build:
1. Fix each confirmed defect above with the smallest root-cause change that keeps Modlist Launcher's invariants intact.
2. Add targeted unit tests in scratch mode covering every fixed path.

Done when: all confirmed items above are fixed and tested, fmt/clippy `-D warnings`/`cargo test --workspace`/smoke scripts pass, and the PR is open from your own worktree. Note: if `theme.slint` changes, coordinate with Vaexil Mod Manager and Keeplight. Remove item I from `## Next Up` in ml-project-state.md and update the plan page before finishing.
```
