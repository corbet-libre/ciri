#!/usr/bin/env bash
# rustfmt with niri's own rustfmt.toml, which uses nightly-only options (group_imports, wrap_comments,
# imports_granularity): the nightly cargo-fmt and rustfmt, found by their toolchain, ahead of the stable ones.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
# The nightly toolchain of the runner may lack the component: add it (idempotent), then require it.
rustup component add rustfmt --toolchain nightly
nightly_cargo=$(rustup which --toolchain nightly cargo)
test -x "$(dirname "$nightly_cargo")/rustfmt" || { echo "nightly rustfmt missing" >&2; exit 1; }
export PATH="$(dirname "$nightly_cargo"):$PATH" RUSTUP_TOOLCHAIN=nightly
cargo fmt --all -- --check
