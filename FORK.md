# smithy-comp — fork constitution

Fork of [YaLTeR/niri](https://github.com/YaLTeR/niri) for
[bloomery](https://github.com/bricelancasterwcp-sudo/bloomery)'s desktop
track (smithy). Spec: bloomery
`docs/superpowers/specs/2026-08-16-smithy-desktop-design.md`.

## The thin-fork law

The delta on the `smithy` branch may contain ONLY what niri's IPC cannot
provide (spec law 3). Everything that can live outside the compositor
lives in `smithy-shell` (bloomery repo). Planned delta ceiling: intent-bar
overlay surface, grant-prompt chrome, window metadata tagging, layout
snapshot/restore hooks, extended event stream. S1 delta: additive files
only, zero upstream-source modifications, no renames — smithy identity is
`resources/smithy.desktop` `Name=` only.

## Branch and rebase discipline

- `smithy` = the delta branch, based on the upstream release tag recorded
  in `.smithy-base` (currently v26.04). Default branch of this repo.
- `main` = untouched mirror of upstream main. Never commit to it.
- Cadence: when upstream publishes a release tag, run
  `scripts/sync-upstream.sh` (use `--dry-run` first). Rebase onto release
  tags only, never onto upstream main.
- After any rebase: build + full test suite green before force-pushing
  (`git push --force-with-lease origin smithy` — never plain `--force`).

## Upstream test baseline

`cargo test --release` on pristine v26.04 (Ubuntu 26.04, rustc 1.96.0,
NVIDIA 595.84): 195 passed, 0 failed. A rebase that changes the failure
count from 0 blocks the push.

## Build deps (Ubuntu 26.04)

gcc clang libudev-dev libgbm-dev libxkbcommon-dev libegl1-mesa-dev
libwayland-dev libinput-dev libdbus-1-dev libsystemd-dev libseat-dev
libpipewire-0.3-dev libpango1.0-dev libdisplay-info-dev

## Delta inventory (keep current)

- FORK.md (this file)
- .smithy-base
- scripts/sync-upstream.sh
- resources/smithy.desktop
