# Modlist Launcher agent notes

## What this is

A small Windows launcher for several portable Mod Organizer 2 installations, such as Wabbajack modlists. Rust and Slint: `crates/core` (platform-neutral logic) and `crates/app` (the window). Public repository, GPL-3.0-only.

## Rules

- The fleet rules in agentic-instructions `AGENTS.md` apply, the PR workflow included.
- Read `ml-project-state.md` first and keep it current; its `Plan artifact:` line names the plan page.
- It follows agentic-instructions `docs/desktop-app-standard.md` (ADR-A01).
- Read `CONTRIBUTING.md` (scratch mode, recipes) and `docs/safety-model.md` before changing behaviour.

## Verify

Windows only: every recipe runs in PowerShell 7, with the Rust pinned in `rust-toolchain.toml`.

Format check, clippy, tests, release check and release build, in scratch:

```bash
just verify
```

The same from a fresh scratch folder, then the three smoke tests on fake modlists:

```bash
just verify-scratch
```

CI's required checks are `verify` and `security` (cargo-deny). A docs-only pull request skips both by design.

## Danger list

- **Never write to a Mod Organizer 2 installation.** Steam's `localconfig.vdf` is written only on an explicit action, with Steam closed and after a backup.
- Run tests and anything by hand in scratch mode (`CONTRIBUTING.md`), never against the installed app's data or the real Steam.
- No network access today (`deny.toml` bans HTTP and TLS crates) and no admin rights.
- `crates/app/ui/theme.slint` and `assets/fonts/` are shared byte for byte with Keeplight and Vaexil Mod Manager.
- Never edit the app kit's copy in `crates/core/src/scratch_guard/`.
- Releases happen only when the owner asks. Never start `release.yml` or install a build from a session.
