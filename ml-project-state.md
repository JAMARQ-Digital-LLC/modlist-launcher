# Modlist Launcher project state

Plan artifact: https://claude.ai/artifact/2qaZ63YM974LMKSFwgbQZD
Atlas plan: ml-plan.md
History: ml-history.md

Working state across sessions; durable detail is in `README.md` and `docs/`.

## Core Project Architecture & Stack

- Windows-only Rust + Slint 1.18 desktop app (software renderer), per-user
  Inno Setup installer plus portable zip. Workspace crates under `crates/`; UI
  in `crates/app/ui/*.slint`.
- `crates/app/ui/theme.slint` and `assets/fonts/` are shared byte-for-byte with
  Keeplight and Vaexil Mod Manager. Keep app-specific paths out of the theme;
  font imports live in `app.slint`. Agree any theme change with those sessions.
- Data: `%LOCALAPPDATA%\Modlist Launcher` (`config.json`, `launcher.log`,
  `steam-backups\`), user-only ACL. Install:
  `%LOCALAPPDATA%\Programs\Modlist Launcher`. Dev builds (anything but
  `scripts/package.ps1` in CI) use `Modlist Launcher Dev` and no Steam; scratch
  variables in `CONTRIBUTING.md`.
- CI: `ci.yml`, jobs `changes`, `verify` (pinned `windows-2025`: `just
verify`, then three smoke scripts on the release build, minimize
  screenshots uploaded every run) and `security` (cargo-deny); `changes`
  skips both required jobs on docs-only PRs: root `*.md`, `docs/**/*.md`,
  `LICENSE*`, 2026-11-17. Required checks are `verify` and `security`
  (branch protection, checked 2026-12-07).
  `advisory-sweep.yml`. `main-build.yml` and `release.yml` follow `verify`
  since card J (2026-12-01): pinned `windows-2025`, `rustup toolchain
install` from `rust-toolchain.toml`, `just` from `taiki-e/install-action`,
  and `just release-check` before anything is built (in `main-build.yml`
  before the stamp, which it would refuse). `main-build.yml` (dispatch on main only: version
  stamped `<version>+main.<sha7>` by `scripts/stamp-version.ps1`, read back by
  `scripts/check-installer-version.ps1`, artifact
  `modlist-launcher-main-<full sha>` with the setup exe and `SHA256SUMS.txt`
  for 7 days; publishes nothing), `release.yml` (dispatch on main only, when
  the owner asks: refuses a tagged or released version, tags main's head
  `v<version>`, makes a draft), `publish-feed.yml` (the owner publishing the
  draft copies the installer to `JAMARQ-Digital-LLC/jamarq-releases` with a
  one-hour token from the `jamarq-releases-publisher` App, org secrets
  `JAMARQ_RELEASES_APP_ID` and `JAMARQ_RELEASES_APP_PRIVATE_KEY`, since 2026-11-26).
- Verify: `just verify` (`scripts/verify.ps1`: fmt, clippy `-D warnings`,
  tests, `release-check`, release build, all in scratch; Rust from
  `rust-toolchain.toml`, 1.100.0), then `scripts/smoke-*.ps1` against the
  release build; `just verify-scratch` does both from a clean environment. Over SSH the two window tests cannot pass (no desktop) and leave a
  `FakeGame-window.exe` holding the output pipe: run the full suite from an
  interactive `schtasks /IT` task, or `--skip` those two.
- **Plan page.** The plan artifact above ("The Modlist
  Launcher Plan", the owner-facing page in five tabs; update it in place, never
  publish a second one).
- **About this file.** Working state across sessions. Durable detail lives in `README.md` and `docs/`
  (`docs/safety-model.md`, `docs/steam-play-button.md`, `docs/adr/`); this file
  holds what is true right now. Created 13 Nov 2026.

## Current Structural Milestones / Active Feature Goals

- **History moved off the plan page (2026-11-23).** Finished work, the dated
  ledger and completed setup now live in `ml-history.md`; the plan page's Done
  tab keeps the last two weeks and links to it (agentic-instructions
  `docs/project-plan-artifact.md`, "Where history lives").
- Order set by the owner on 13 Nov 2026: stage 05 accessibility, then 06 a
  first GitHub Release (`v0.1.0`, unsigned, not announced), then 08 the
  "An update is available" notice.
- Stage 07 code signing is set aside (owner, 13 Nov 2026): the launcher is a
  tool for now and may be absorbed into Vaexil Mod Manager, or kept as a
  separate download. No public launch planned. Revisit signing (SignPath
  Foundation) only if it is offered on its own to other people.
- Stage 05 scope: live Narrator (owner listens), keyboard-only flows, Windows
  contrast themes, display scales 100-200% and mixed-DPI monitors, the
  off-screen card missing from the UIA tree. Leads: Slint's ScrollView already
  scrolls a focused control into view (Vaexil Mod Manager, 12 Nov), so the
  cards' `focused-card` tracking may only be needed for arrow keys.
- Stage 08 reads `modlist-launcher-latest/release.json` (url + sha256) from
  the shared feed: owner leaning yes on 13 Nov, default recorded on the plan.
  The owner's words (23 Oct): no auto-update, but "An update is available"
  with an easy click-to-download-and-install button.
- Claude in the app (draft-only, per agentic-instructions "Claude In The
  Apps", #416) is a future option if a language task appears; nothing planned.
  Recorded on the plan page's Roadmap tab, "Set aside for now" (14 Nov, from
  the App consolidation session); nothing pending (checked 18 Nov).
- Long-run fold: Vaexil Mod Manager's E9 plans an `mo2` backend for existing
  MO2 setups, so this launcher may be absorbed there; its hung-MO2 handling
  (#21) is the model for that backend.

## Active Task State & Known Regressions

- **Agent notes (2026-12-07).** Added `AGENTS.md` and the `CLAUDE.md` adapter (`@AGENTS.md`), so every tool finds the same repo instructions.
- **2026-12-05: `windows` 0.101 (branch `fix/windows-0-101-bstr`, worked from the Mac).** `windows` bumped 0.62 to 0.101 in `crates/app` (Slint keeps its own 0.62 copy in the lockfile); windows-strings 0.101 dropped `Display` for `BSTR`, so `platform::texts` converts with `String::from_utf16_lossy`. Checked on the Mac with `cargo check`/`clippy -D warnings` for `x86_64-pc-windows-msvc` and `cargo deny`; CI's Windows runner is the proof. Replaces Dependabot #50.
- **2026-12-05: yanked `pin-project-lite` (branch `fix/yanked-pin-project-lite`, worked from the Mac).** crates.io yanked `pin-project-lite` 0.2.17, which Slint pulls in through `tracing`, so `security` (cargo-deny) failed with `error[yanked]` on Dependabot #50 and would have failed on `main` at its next run. `cargo update -p pin-project-lite` moved it to 0.2.19; `cargo deny check` passes locally. Lockfile only, no version bump. Dependabot PRs pass once they bring `main` in.
- **2026-12-01: card J, release workflows on the Batch 3 conventions (branch `chore/release-workflows-batch3`).** `release.yml` and `main-build.yml` moved from `windows-latest` and `dtolnay/rust-toolchain@stable` to `windows-2025`, `rustup toolchain install` and `just` from `taiki-e/install-action`, with `just release-check` before any build. `main-build.yml` runs it before `stamp-version.ps1` (checked on the Mac: release-check passes 0.1.0 and refuses `0.1.0+main.abc1234`). Neither workflow has run with the change: both refuse any ref but main, so the first proof is the next main build from Atlas and the first `release.yml` run (card C). `publish-feed.yml` is unchanged: it runs on `ubuntu-latest` like `ci.yml`'s `changes` and `security`, and builds no Rust.
- **2026-12-01: desktop app standard Batch 3 (agentic-instructions#941, branch `chore/batch3-app-standard`).** `justfile` with the fleet's recipe names (`verify-scratch` and `release-check` for the standard's `verify:scratch` and `release:check`: just names can't hold `:`), `scripts/verify.ps1` and `scripts/release-check.ps1`, `rust-toolchain.toml` 1.100.0 (MSRV stays 1.92), CI jobs `verify`/`security` on `windows-2025`, and the app kit's `scratch-guard` (kit v2, c31ccad) copied into `crates/core/src/scratch_guard/` with `crates/core/scratch-guard.sha256` (`sha2` 0.11 dev-dependency for its record test); `scratch::resolve` runs the kit's `resolve` last, identity `com.jamarq.modlist-launcher`, legacy folder `Modlist Launcher`. Done like Vaexil Mod Manager #60 and Keeplight. Other kit modules don't apply (Mac Keychain, AppKit activation, Mac signing and Tauri updater, macOS hidden-launch smoke). Branch protection rename is the owner's.
- **2026-11-29: second-opinion audit (credit job 44, branch `docs/gemini-audit-2026-11`).** An outside model read tracked source at `4cc58d0` across three calls: `core-scripts` (17 findings), `app-1` (17), and `app-2` (14). Every finding was checked against the code: 48 confirmed, 0 dropped. Carded as Next Up E to I, worst first; nothing was fixed. $5.43 at list price (~$2.72 net after 50% credit-back). Docs only.

- **Docs check (2026-11-28, `[docs-check-2026-11]`, branch `docs/docs-check-fixes`).** `SECURITY.md` now lists every `localconfig.vdf` write trigger (Apply, Restore, removing a connected modlist, uninstall), matching `docs/safety-model.md`.
- **Scratch safety (2026-11-25, agentic-instructions `[app-scratch-safety]`, branch `fix/scratch-safety`).** Dev identity: only a CI `scripts/package.ps1` build sets `MODLIST_LAUNCHER_RELEASE_BUILD=1` (compile time); every other build keeps data in `%LOCALAPPDATA%\Modlist Launcher Dev` and reads no Steam unless `MODLIST_LAUNCHER_STEAM=live`. Scratch variables `MODLIST_LAUNCHER_SCRATCH`, `_DATA_DIR` (old `_DATA` kept as an alias), `_STEAM` (fake Steam folder), `_NETWORK`, `_SECRETS` in `crates/core/src/scratch.rs`; with `SCRATCH=1` the app refuses to start on the release/dev data folder, `%APPDATA%` or the real HKCU SteamPath, and refuses starting programs, writing shortcuts or writing `localconfig.vdf` outside the scratch data folder and temp. Tests are always scratch (`cfg(test)`); all four scripts set the five variables, and the three smokes refuse the installed exe. Data folder ACL is current user only (no SYSTEM or Administrators: the installer never reads it), applied at every launch, read back by a test. No network and no single-instance lock existed, so nothing to change there. The installed 25 Oct build keeps its folder and the real Steam.
- **CI draft gate (2026-11-24, `[ci-draft-skip-rollout]` in agentic-instructions).** A draft pull request runs only `changes` and its secret scan; the heavy jobs skip until it is marked ready, when `ready_for_review` runs them all. Pushes to `main` and schedules run everything as before.

- **ADRs (2026-11-22).** `docs/architecture-decisions.md` holds 2 local ADRs (0001 Rust and Slint with the software renderer, 0002 the Vaexil theme; each listed with a pointer to its file in `docs/adr/`, numbers unchanged) and the central ADRs this repo follows, generated by agentic-instructions `scripts/adr-sync.mjs` (never edit that section by hand).
- **2026-11-22: `url` 2.5.9 for RUSTSEC-2026-0592** (agentic-instructions `[url-2.5.9-slint]`, branch `fix/url-2.5.9`). `cargo update -p url --precise 2.5.9` moved `url` 2.5.8 to 2.5.9 and `form_urlencoded` 1.2.2 to 1.2.3 in `Cargo.lock`: no manifest change and no advisory exception. `cargo deny check` passes without the ID.
- **2026-11-18: main builds for Atlas's Reinstall** (Next Up A, this repo's
  part of Atlas Z). `main-build.yml` added; `release.yml` moved from the `v*`
  tag push to the owner's dispatch. The branch run (a temporary push trigger,
  removed before review, because a dispatch needs the file on main), run
  44449548154 at `439a976`, read `0.1.0+main.439a976` back from Setup, the
  uninstall entry, the installed exe and the Settings line, with the install
  in `%LOCALAPPDATA%\Programs\Modlist Launcher`. The setup exe's binary file
  version is now the numeric part (`VersionInfoVersion`), its product version
  and the uninstall entry's DisplayVersion the full stamp. Still to come
  elsewhere: the row in the Atlas worker's app table (Atlas Z), which must
  keep `%LOCALAPPDATA%\Programs\Modlist Launcher`. The first real Reinstall
  is the owner's, from Atlas. The repository is public, so the artifact is
  downloadable by any signed-in GitHub user (GPL source; Atlas checks the
  digest).

- **2026-11-18: joined Tier A auto-merge** (owner). `.github/workflows/dependabot-auto-merge.yml` is the fleet template on `ubuntu-latest`, because the repository is public. Dependabot minor and patch PRs merge themselves through the jamarq-automerge App once the required checks pass; majors still wait for review.
- **2026-11-18: moved from `jmars319` to `JAMARQ-Digital-LLC`** (owner's decision, so Claude sessions on the PCs need one org-owned fine-grained token). Repository id, settings, `main` protection (Lint, test, and build; Dependency policy) and the `JAMARQ_RELEASES_TOKEN` secret carried over, and old URLs redirect. Clones on the Mac, JASON-PC and JASON-PC-2 now point at the org. The `repository` field, installer URLs and doc links name the org. Releases and update feeds were never here (they are in `JAMARQ-Digital-LLC/jamarq-releases`).
- Installed exe is the 25 Oct build of `99595b6` (#21); main at `b510def`
  (#26) differs only in dependencies, a test fix and workflows.
- After the 8 Nov account move all four Steam Play hooks were re-applied and
  point at `C:\Users\Jason\...\modlist-launcher.exe`; Steam Play worked 4 times
  through 12 Nov.
- No releases or tags; release and feed workflows have never run (checked
  18 Nov). A release now needs the owner to start `release.yml` and then
  publish its draft.
- Watch: one copy left open four days kept running after its window closed
  (Oct); not reproduced.

## Temporary Logic Rules & Constraints

- No network access except the planned update check, which must use WinHTTP
  via the `windows` crate (deny.toml bans HTTP/TLS crates), be opt-out in
  Settings, download only on click, and be recorded in the decision log and
  `docs/safety-model.md`.
- No auto-update. New modlists are never added without the owner's OK.
- The `+main` rule, for stage 08's notice (test-ready): compare only the
  version before "+". An installed `X.Y.Z+main.<sha>` is not told about
  `X.Y.Z` or older, and is told about `X.Y.(Z+1)`. Cases: installed
  `0.1.0+main.abc1234` vs feed `0.1.0` -> no notice; vs `0.0.9` -> no
  notice; vs `0.1.1` -> notice; installed `0.1.0` vs `0.1.0` -> no notice.
- Official releases only when the owner asks (owner, 2026-11-18); main
  builds are the normal way to update JASON-PC. Never install by hand from a
  session.
- Steam's `localconfig.vdf` is written only while Steam is closed, always
  after a backup.
- `assets/icon.svg` and `scripts/generate-icon.ps1` change together; tell the
  Mac coordinating session the merge commit.
- The app kit's scratch guard (`crates/core/src/scratch_guard/`, record
  `crates/core/scratch-guard.sha256`) is a byte-identical copy: never edit
  it here; change `jamarq-app-kit` and copy it again (agentic-instructions
  `scripts/app-kit-conformance.mjs` checks it).
- pin-utils RUSTSEC-2026-0441 is ignored until 2027-02-08; fix together with
  Keeplight and Vaexil Mod Manager.
- chrono RUSTSEC-2026-0543 is ignored in `deny.toml` until 2027-02-17 (owner
  go 2026-11-17), cargo-deny only: Slint's i-slint-core needs it and no release
  drops it. Remove it when Slint does; same entry in Keeplight and Vaexil Mod Manager.

## Next Up

Order (owner, 2026-11-18: "go with current defaults"): B, C, D (A, the main
build, landed 18 Nov). B to D are the stages the owner ordered on 13 Nov (05,
06, 08). B stays a card, not started, until the owner says go. E to I come from
the 2026-11 second-opinion audit (credit job 44, added 2026-11-29 at the end,
worst first; not yet ordered by the owner). J (the Batch 3 leftover in the
release workflows) landed 2026-12-01.

### B. Stage 05: accessibility beyond the automation tree

Waits on the owner's go, and needs about 10 minutes of the owner listening to
live Narrator. Check Narrator on the cards, Play and Open MO2, the notices,
Settings and the dialogs; every flow keyboard-only, including Apply Steam Play,
Restore and End MO2; Windows contrast themes; display scales 100-200%, mixed-DPI
monitors and "Make text bigger"; and the known gap, a card scrolled out of view
missing from the UIA tree (23 Oct). Fix findings here, each with a test
or smoke script, and record a checklist in `docs/`. No new dependencies;
`theme.slint` changes are agreed with Keeplight and Vaexil Mod Manager. Lead:
Slint's ScrollView already scrolls a focused control into view (VMM, 12 Nov).
Medium, 2 to 3 PRs.

### C. Stage 06: first GitHub Release

Unsigned, not announced (owner, 13 Nov). `release.yml` runs on the owner's
dispatch on main (since 18 Nov), tags main's head `v<version>` and makes the
draft. CI builds the zip and installer
into a draft; the owner publishes, and publishing copies the installer to
`jamarq-releases`. First real run of both workflows, so the first try may need
a fix. Decide whether it ships as 0.1.0. That run is also the first of
`release.yml` on `windows-2025` with `just release-check` (card J,
2026-12-01). Small, after B.

### D. Stage 08: "An update is available"

A notice with a button that downloads the installer, checks its SHA-256 and
runs it; no auto-update. Default (owner leaning yes, 13 Nov): read
`modlist-launcher-latest/release.json` from the shared feed once a day through
WinHTTP, with a Settings switch to turn it off. The app's first network
access: record it in the decision log and `docs/safety-model.md`. Compare only
the version before "+" so `+main` builds are offered the next release (the
test-ready cases are under Temporary Logic Rules); VMM's
E8 self-updater (vaexil-mod-manager#35) is the model. Medium, after C.

### E. Scratch containment, shell open safety and config path hardening

Reject ancestor `MODLIST_LAUNCHER_DATA_DIR` and uncollapsed `..` escapes in `scratch.rs`, resolve real folders even when `LOCALAPPDATA`/`APPDATA` are cleared, guard `explorer.exe` in `platform/shell.rs` with `check_scratch_path` + `is_dir()` + `,`/`=` quoting + reserved DOS names, and guard `config.rs` CurDir paths. Source: 2026-11 second-opinion audit (credit job 44), checked 2026-11-29. Brief: `docs/feature-briefs/audit-scratch-shell-and-config.md`

### F. Steam VDF case/nesting fixes and hook restore orchestration

Prefer exact-case keys and backtrack duplicate sections in `vdf.rs`, bound `insert_at` against `*open` in `launch_options.rs`, clear competing modlist hooks on the same `(account_id, app_id)` in `gui/steam.rs`, compute orphans after restoring hooked entries in `headless.rs`, check `save_or_report()` return, and report rollback errors. Source: 2026-11 second-opinion audit (credit job 44), checked 2026-11-29. Brief: `docs/feature-briefs/audit-steam-vdf-and-hooks.md`

### G. MO2 launch tracking, script-extender loaders, INI UTF-8 and process checks

Keep `--steam` and `Games::update` tracking active through script-extender loaders (`skse64_loader.exe`/`f4se_loader.exe`), stop treating `ERROR_ACCESS_DENIED` in `OpenProcess` as process exit, reassemble UTF-8 and cap `\x` hex escapes to 4 digits in `ini.rs`, and add separator boundaries in `mo2.rs`. Source: 2026-11 second-opinion audit (credit job 44), checked 2026-11-29. Brief: `docs/feature-briefs/audit-mo2-launch-ini-and-processes.md`

### H. Window UI: modal focus trapping, sheet/ComboBox scroll, Edit/Card state and standalone themes

Disable background `Banner`/`EmptyState` buttons when `root.modal` is true, add scrolling to `Sheet` and `ComboBox` popups (coordinating `theme.slint` with VMM and Keeplight), fix `EditSheet` custom artwork and missing executable/profile handling, fix `cards.rs`/PID pruning/startup scan banner, and apply `Palette.color-scheme` to standalone windows. Source: 2026-11 second-opinion audit (credit job 44), checked 2026-11-29. Brief: `docs/feature-briefs/audit-window-ui-and-sheets.md`

### I. Installer privileges, package zip disposal and PowerShell 5.1 smoke fix

Remove `PrivilegesRequiredOverridesAllowed=dialog` from `packaging/installer.iss` so uninstall never elevates into the wrong profile, dispose `ZipFile::OpenRead` in `scripts/package.ps1`, and replace PowerShell 7 `3L` with `[int64]3` in `scripts/smoke-arrow-keys.ps1`. Source: 2026-11 second-opinion audit (credit job 44), checked 2026-11-29. Brief: `docs/feature-briefs/audit-packaging-and-scripts.md`

## Context Compaction Checklist

- Keep the plan artifact line first; the URL does not change.
- Record open PRs, the installed build, and any owner decision here.
- Update this file when a stage lands or a rule changes.
