#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# What the release workflow publishes to crates.io, up to the upload, so a change cannot make a crate unpublishable
# (a path or git dependency, a missing field or version, a file outside the package). Needs a clean tree.
#   1. `cargo publish --workspace --dry-run --locked`: packages every package that is not `publish = false`, resolves
#      them against each other (they are not on crates.io yet) and builds each package, without the upload.
#   2. PACKAGES in .github/workflows/release.yml is the set of those packages.
#   3. Each published crate holds a copy of the root LICENSE (a package cannot reach the repository root).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

cargo publish --workspace --dry-run --locked

published="$(cargo metadata --no-deps --format-version 1 | jq -r '[.packages[] | select(.publish != []) | .name] | sort | join(" ")')"
listed="$(sed -n 's/^ *PACKAGES: *//p' .github/workflows/release.yml | tr ' ' '\n' | sort | tr '\n' ' ' | sed 's/ $//')"
if [ "$published" != "$listed" ]; then
  echo "release.yml PACKAGES is '$listed' but the publishable packages are '$published'" >&2
  exit 1
fi

for dir in $(cargo metadata --no-deps --format-version 1 | jq -r '.packages[] | select(.publish != []) | .manifest_path | sub("/Cargo.toml$"; "")'); do
  cmp -s LICENSE "$dir/LICENSE" || { echo "$dir/LICENSE differs from the root LICENSE" >&2; exit 1; }
done
echo "publish check passed: $listed"
