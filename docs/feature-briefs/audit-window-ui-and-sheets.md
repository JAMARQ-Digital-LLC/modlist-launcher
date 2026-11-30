# Modlist Launcher: Window UI: modal focus trapping, sheet/ComboBox scroll, Edit/Card state and standalone themes (Feature session brief)

Status: carded 2026-11-29 as Next Up item H in `ml-project-state.md`, from the 2026-11 second-opinion audit (credit job 44, 12 confirmed findings at `4cc58d0`). Not started.

**Title line:**

```
win: Modlist Launcher — Window UI: modal focus trapping, sheet/ComboBox scroll, Edit/Card state and standalone themes
```

**Paste as the first message:**

```
Disable background `Banner`/`EmptyState` buttons when `root.modal` is true, add scrolling to `Sheet` and `ComboBox` popups (coordinating `theme.slint` with VMM and Keeplight), fix `EditSheet` custom artwork and missing executable/profile handling, fix `cards.rs`/PID pruning/startup scan banner, and apply `Palette.color-scheme` to standalone windows.

Read first: ml-project-state.md (Next Up H), CONTRIBUTING.md, SECURITY.md, and the files named below.

Facts, checked 2026-11-29 by reading origin/main at 4cc58d0 (2026-11 second-opinion audit, credit job 44; all confirmed; no fix made):
- [medium] `crates/app/src/gui/edit.rs:309` — crates/app/src/gui/edit.rs:259-262 falls back to Artwork::Automatic when artwork_index == 1 with no new/existing custom artwork, making the validation check at lines 309-315 unreachable dead code and silently saving Automatic.
- [medium] `crates/app/src/gui/edit.rs:202` — crates/app/src/gui/edit.rs:202-208 maps a missing play executable or profile to index 0 via unwrap_or(0), hiding the validation warning in Edit and silently resetting play_action to OpenMo2 and profile to None on Save.
- [medium] `crates/app/src/cards.rs:40` — crates/app/src/cards.rs:38-41 falls back to index 0 when inst.profile is missing from install.profiles even though inst.profile remains Some and launches still pass -p <deleted_profile>, misrepresenting selection and blocking direct re-selection of index 0.
- [medium] `crates/app/ui/app.slint:206` — `crates/app/ui/app.slint:206-228` leaves `Banner` and `EmptyState` buttons enabled while `root.modal` is true, and `Sheet` (`theme.slint:444-493`) only blocks pointer clicks without trapping Tab focus, allowing keyboard navigation to activate background buttons behind an open modal.
- [medium] `crates/app/ui/theme.slint:448` — `crates/app/ui/theme.slint:448,458` caps `Sheet` panel height to `min(root.height - 48px, content.preferred-height)` with `clip: true` and no `ScrollView`, clipping bottom action buttons in `EditSheet`, `ActionsSheet`, and `SettingsSheet` at valid window heights down to `min-height: 460px`.
- [medium] `crates/app/ui/theme.slint:388` — `crates/app/ui/theme.slint:388-426` renders all `ComboBox` `PopupWindow` items in an unbounded `VerticalLayout` with no `ScrollView` or max height, so long lists clip past window bounds.
- [low] `crates/app/src/gui/edit.rs:325` — crates/app/src/gui/edit.rs:325-335 applies self.edit.new_artwork unconditionally on save without checking whether artwork_index is still 1 (Custom image), ignoring a subsequent switch back to Automatic or None.
- [low] `crates/app/src/gui/mod.rs:86` — crates/app/src/gui/mod.rs:85-90 inserts PIDs into observed and windowed without ever pruning exited PIDs (unlike observe_mo2_windows at line 373), risking misclassification if Windows reuses a PID.
- [low] `crates/app/src/gui/mod.rs:155` — crates/app/src/gui/mod.rs:154-155 builds initial cards without calling observe_mo2_windows() or games.update(...), leaving already-running games as NotRunning until the first 3-second timer tick at line 182.
- [low] `crates/app/src/gui/mod.rs:408` — crates/app/src/gui/mod.rs:408-414 overwrites the banner without clearing self.scan.startup_shown, so crates/app/src/gui/scan.rs:202 returns early after the newer banner is dismissed and drops the unreviewed startup notice (contradicting README.md:25).
- [low] `crates/app/src/gui/scan.rs:259` — crates/app/src/gui/scan.rs:134-188 starts a rescan without clearing self.scan.candidates, so reopening the Scan sheet while a rescan is running hits the false branch at line 259 and resets ScanDraft, dropping the active timer.
- [low] `crates/app/ui/app.slint:268` — Only `AppWindow` (`crates/app/ui/app.slint:108`) updates `Palette.color-scheme` from `Ui.appearance`, so standalone windows `SteamChooser`, `MessageWindow`, `PromptWindow`, and `WaitWindow` ignore forced Light/Dark settings.

Build:
1. Fix each confirmed defect above with the smallest root-cause change that keeps Modlist Launcher's invariants intact.
2. Add targeted unit tests in scratch mode covering every fixed path.

Done when: all confirmed items above are fixed and tested, fmt/clippy `-D warnings`/`cargo test --workspace`/smoke scripts pass, and the PR is open from your own worktree. Note: if `theme.slint` changes, coordinate with Vaexil Mod Manager and Keeplight. Remove item H from `## Next Up` in ml-project-state.md and update the plan page before finishing.
```
