#!/usr/bin/env bash
# Ports the Linux CI jobs: downstream-contract, test, feature-combination
# checks, randomized/slow tests, visual-test build, msrv, clippy, rustfmt.
# Alpine-musl, fedora-container and freebsd-vm jobs are platform-only
# (documented in REVIEW.md, not ported). Release workflow is separate.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# --pure wipes the environment: preserve the provisioned compiler PATHs so
# the explicit MSRV/nightly binaries below resolve to the actual toolchains.
# nix-shell --pure rebuilds PATH from the shell's inputs and ignores --keep PATH, so the compiler
# directories the caller provisioned are appended inside the shell explicitly.
CALLER_PATH="$PATH"
nix_shell() {
  nix-shell -I "nixpkgs=$NIXPKGS_SRC" --pure --keep CARGO_HOME --keep RUSTUP_HOME .ci/check-shell.nix \
    --run "export PATH=\"\$PATH:$CALLER_PATH\"; $1" 2>&1
}

echo "--- downstream product contract (CI verbatim; needs full git history)"
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  echo "shallow checkout: fetching the full history the contract needs"
  git fetch --quiet --unshallow origin || git fetch --quiet --unshallow || true
fi
git cat-file -e e395a274^{commit} || { echo "contract commit e395a274 is missing from the checkout"; exit 1; }
test -x resources/ciri-session
test -f resources/ciri.desktop
test -f resources/ciri.service
test -f resources/ciri-portals.conf
! git ls-files | grep -E '(^|/)(nixciri|home/richc)(/|$)'
! grep -R -n -E \
  'CIRI_SOCKET|ciri[.].*[.]sock|[.]config/niri|/etc/niri|ExecStart=niri|niri[.]desktop|niri[.]service' \
  Cargo.toml src resources README.md UPSTREAM.md
grep -q 'name = "ciri"' Cargo.toml
grep -R -q 'NIRI_SOCKET' src
grep -F -q 'format!("niri.{wayland_socket_name}.{}.sock"' src/ipc/server.rs
grep -q 'XDG_CURRENT_DESKTOP", "ciri"' src/main.rs
test "$(git show --format= --name-only e395a274 | sort -u)" = "src/backend/tty.rs"
git show --format= e395a274 | git patch-id --stable > /tmp/software-egl.patch-id
test -s /tmp/software-egl.patch-id

echo "--- test (CI verbatim)"
nix_shell "cargo test --no-run --all --exclude niri-visual-tests"
nix_shell "cargo test --all --exclude niri-visual-tests -- --nocapture"

echo "--- feature combinations (CI verbatim)"
nix_shell "cargo check --no-default-features"
nix_shell "cargo check --no-default-features --features dbus"
nix_shell "cargo check --no-default-features --features systemd"
nix_shell "cargo check --no-default-features --features dinit"
nix_shell "cargo check --no-default-features --features xdp-gnome-screencast"
nix_shell "cargo check"
nix_shell "cargo build --features profile-with-tracy"

echo "--- randomized and slow tests (CI verbatim env; heavy by design)"
export RUST_BACKTRACE=1 RUN_SLOW_TESTS=1 PROPTEST_CASES=200000 PROPTEST_MAX_LOCAL_REJECTS=200000 PROPTEST_MAX_GLOBAL_REJECTS=200000 PROPTEST_MAX_SHRINK_ITERS=200000
nix_shell "cargo test --no-run --all --exclude niri-visual-tests --release"
nix_shell "cargo test --all --exclude niri-visual-tests --release"

echo "--- visual tests build only (CI builds; running needs a compositor)"
nix_shell "cargo build --package niri-visual-tests"

echo "--- msrv 1.87.0 (CI-verbatim pin; explicit actual binary)"
MSRV_CARGO="$(rustup which --toolchain 1.87.0 cargo)"
test -x "$MSRV_CARGO"
"$MSRV_CARGO" --version
nix_shell "$MSRV_CARGO check --all-targets"

echo "--- musl target (alpine-container gate adapted: same features, explicit musl linker)"
export CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER="$(command -v musl-gcc)"
nix_shell "cargo build --target x86_64-unknown-linux-musl --no-default-features --features dbus,xdp-gnome-screencast"

echo "--- clippy (CI verbatim)"
nix_shell "cargo clippy --all --all-targets"

echo "--- rustfmt via nightly (explicit actual binary)"
NIGHTLY_CARGO="$(rustup which --toolchain nightly cargo)"
NIGHTLY_RUSTC="$(rustup which --toolchain nightly rustc)"
export RUSTC="$NIGHTLY_RUSTC" CARGO="$NIGHTLY_CARGO" RUSTUP_TOOLCHAIN=nightly
export PATH="$(dirname "$NIGHTLY_RUSTC"):$PATH"
test -x "$NIGHTLY_CARGO"
"$NIGHTLY_CARGO" fmt --all -- --check
