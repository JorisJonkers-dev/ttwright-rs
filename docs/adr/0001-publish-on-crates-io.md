---
status: accepted
date: 2026-12-13
---
# The library crates are published on crates.io

**Accepted.** The Toolbox depends on ttwright-rs through a git submodule and a path. Publishing the crates lets it depend
on a version instead (Toolbox issue 1101). Nothing is published by the change that records this: there is no crates.io
token yet, and the first publish is the owner's call.

## Which crates

The Toolbox's `raul-drivers` uses `ttwright-core` and `ttwright-contract`; its tests use `ttwright-testkit`. Published:

| Order | Package | Why |
| --- | --- | --- |
| 1 | `ttwright-contract` | consumed; needed by `ttwright-core` and `ttwright-cli` |
| 2 | `ttwright-core` | consumed: the installer library |
| 3 | `ttwright-cli` | the `ttwright` program (`cargo install ttwright-cli`) |

Not published, `publish = false`: `ttwright-testkit` (synthetic fixtures; only dev-dependencies name it, by path alone,
which cargo drops from a package), `xtask`, and the fuzz and coverage-gate workspaces. The Toolbox's tests that use the
test kit keep using the path. The crate names were free on crates.io on 2026-12-13 and are already prefixed.

## Versions

One version for the whole workspace: release-please (`release-type: simple`) bumps `workspace.package.version`, and the
`version` next to the path of `ttwright-core` and `ttwright-contract` in `[workspace.dependencies]`, on lines annotated
`x-release-please-version` (the `generic` updater, which also bumps `package.nix`). `release.yml` then refreshes the
lock entries as before. A caller should use one version of every `ttwright-*` crate.

## What a package holds

`src/`, `Cargo.toml`, a short `README.md` and a copy of `LICENSE`. Tests, examples, the Contract schemas (`contracts/`,
released as assets) and docs stay in the repository: the tests need `ttwright-testkit`, which is not published.
3 to 53 files, 113 to 513 KiB per package (34 to 124 KiB compressed). No game data: the packages hold sources only.
`scripts/check-publish.sh` fails when a licence copy differs from the root `LICENSE` or when `PACKAGES` in
`release.yml` differs from the set of packages that are not `publish = false`.

## Licence

GPL-3.0-only, upstream's licence, kept with the authors' credit (`FORK.md`; `authors` in `Cargo.toml` names upstream's
author). Third-party licences are checked by `deny.toml`, which now checks the crates' own licence too (the
`[licenses.private]` ignore is gone). `ttwright-core` links LAME through `mp3lame-encoder` (LGPL-3.0, an exception
in `deny.toml`): compatible with GPL-3.0, and a user of the library links it too, so a binary built from these crates
is distributed under GPL-3.0 terms with the LAME source available from crates.io.

## How it is checked and released

- `scripts/check-publish.sh` (the pipeline's Publish dry run step) runs `cargo publish --workspace --dry-run
  --locked`. Since Cargo 1.90 that packages every publishable crate, resolves them against each other from a
  temporary local registry (so crates that are not on crates.io yet resolve) and builds each package, up to the upload.
- After the tag, the `crates-io` job of `release.yml` publishes the packages of `PACKAGES` in order, one `cargo publish
  --locked --package` each. A version already on crates.io is skipped, so a run can be repeated. A crate that needs a
  sibling published a moment ago is tried again (10 attempts, 30 seconds apart) while the index lacks it.
- Authentication: Trusted Publishing (OIDC) once a crate exists and has a configuration; the secret
  `CARGO_REGISTRY_TOKEN` for a crate that does not exist yet. The setup is written above the job.
- `serde` and `pin-project-lite` in `Cargo.lock` moved off yanked versions (1.0.228 and 0.2.19).
- A published version can be yanked but never deleted, and a name is taken for good.
