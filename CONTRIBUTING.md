# Contributing

Bug reports and pull requests are welcome. Modlist Launcher is small on purpose: one job, done safely, with no network access.

## Before you start

- For anything bigger than a fix, open an issue first so we can agree on the approach.
- Read the [safety model](docs/safety-model.md). Changes must keep its promises:
  - never write to an MO2 installation;
  - change Steam settings only on an explicit action, with Steam closed and after a backup;
  - make no network connections;
  - need no admin rights.
- Design decisions are recorded in [docs/adr](docs/adr). The look comes from the Vaexil theme in `crates/app/ui/theme.slint` (ADR 0002). Use its components and `Theme` tokens rather than new colours.

## Working on it

You need Rust (`rust-toolchain.toml` pins 1.100.0 with clippy and rustfmt; rustup installs it), the MSVC Build Tools, [just](https://github.com/casey/just) and PowerShell 7.

### Dev builds and scratch mode

Any build except the one `scripts/package.ps1` makes in CI is the **dev app** (a debug build, `cargo build --release`, a worktree build). It keeps its files in `%LOCALAPPDATA%\Modlist Launcher Dev`, never `%LOCALAPPDATA%\Modlist Launcher`, and does not read the real Steam unless `MODLIST_LAUNCHER_STEAM=live` asks for it by name. The launcher has no single-instance lock, so a dev copy and the installed one can run side by side.

For tests, smoke scripts and anything an agent runs, use **scratch mode**:

| Variable | Value |
| --- | --- |
| `MODLIST_LAUNCHER_SCRATCH` | `1` |
| `MODLIST_LAUNCHER_DATA_DIR` | A throwaway folder (required). The old name `MODLIST_LAUNCHER_DATA` still works. |
| `MODLIST_LAUNCHER_STEAM` | A fake Steam folder, or unset for no Steam. `live` is refused. |
| `MODLIST_LAUNCHER_NETWORK` | `offline`. The launcher makes no network connections; `live` is refused. |
| `MODLIST_LAUNCHER_SECRETS` | `memory`. The launcher stores no secrets; `keychain` is refused. |

With `MODLIST_LAUNCHER_SCRATCH=1` the launcher refuses to start if the data folder is inside the release or dev data folder, `%APPDATA%`, `%LOCALAPPDATA%` outside its `Temp`, any folder named `Modlist Launcher`, `~/.config/jamarq` or the real Steam folder (from `HKCU\Software\Valve\Steam\SteamPath`), and it refuses to start a program, write a shortcut or write Steam's settings anywhere outside the scratch data folder and the temp folder. So a scratch run can never start a real MO2 or game, or change the real Steam `localconfig.vdf`. Tests always run in scratch (`cfg(test)`), each test process with its own data folder under temp, and the smoke scripts set all five variables. A dev build also refuses a data folder inside any folder named `Modlist Launcher`, scratch or not. The rules every JAMARQ app shares come from the app kit's scratch guard, copied unchanged into `crates/core/src/scratch_guard/` with its record `crates/core/scratch-guard.sha256`; never edit the copy (change it in `jamarq-app-kit` and copy it again). The data folder's access list grants only your account, set when it is created and again at each launch.

The recipes in `justfile` are the fleet's script names:

| Recipe | What it does |
| --- | --- |
| `just verify` | Format check, clippy `-D warnings`, tests, `release-check` and the release build, all in scratch (`scripts/verify.ps1`). |
| `just verify-scratch` | `verify` with any `MODLIST_LAUNCHER_*` variables you had cleared first, then the three smoke scripts on fake modlists. |
| `just dev` | The window as a debug build (always the dev app). |
| `just build-desktop` | The release build of `modlist-launcher.exe` (still the dev app outside CI packaging). |
| `just package-desktop` | The portable zip and installer, via `scripts/package.ps1`. |
| `just release-check` | The version is `MAJOR.MINOR.PATCH` and agrees in `Cargo.toml`, every crate and `Cargo.lock`. |

CI's `verify` job runs `just verify` and the three smoke scripts on every pull request, and its `security` job runs `cargo deny check`. `cargo deny` bans HTTP and TLS crates and rejects yanked or vulnerable ones. Both CI checks must pass before a pull request can merge. A pull request that changes only root Markdown, Markdown under `docs/` or `LICENSE` skips both checks, which then pass as skipped; a `.github/` change always runs them.

- Keep each pull request to one change.
- Add tests for behaviour that can be tested. Platform-neutral logic belongs in `crates/core`, where it is unit tested.
- For UI changes:
  - check light and dark mode;
  - check keyboard use: Tab, arrow keys between cards, Space/Enter;
  - check that controls have screen-reader labels.
- Update the README or docs when behaviour changes.

## License

By contributing you agree that your work is licensed under [GPL-3.0-only](LICENSE), like the rest of the project.
