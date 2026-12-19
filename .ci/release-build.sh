#!/usr/bin/env bash
# The files of a ciri release, made by the release run (`cidr release build`): the vendored
# dependencies archive that distribution packagers build from. The version and the output
# directory come from the release run.
set -euo pipefail
: "${CIDR_RELEASE_DIR:?run by cidr release build}"
: "${CIDR_RELEASE_VERSION:?run by cidr release build}"
root=$(git rev-parse --show-toplevel)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git -C "$root" archive HEAD | tar -x -C "$work"
cd "$work"
mkdir .cargo
cargo vendor --locked > .cargo/config.toml
tar -cJf "$CIDR_RELEASE_DIR/ciri-${CIDR_RELEASE_VERSION}-vendored-dependencies.tar.xz" vendor/
