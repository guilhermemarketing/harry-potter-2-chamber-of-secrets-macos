#!/bin/bash
# Use a disposable checkout. The caller's installation and game data stay outside the build.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
tag=compiled-rust-player-preview-2026-12-24
revision=b799437e143908c0ab05b1545b640e62d84fb321
upstream=https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc.git
case "${1:-build}" in
    --prepare-only|build) ;;
    *) echo "Uso: $0 [--prepare-only]" >&2; exit 2 ;;
esac
mkdir -p .build
checkout="$(mktemp -d "$root/.build/engine.XXXXXXXX")"
git clone --filter=blob:none --depth 1 --single-branch --branch "$tag" --no-checkout "$upstream" "$checkout"
cd "$checkout"
if [[ "$(git rev-parse HEAD)" != "$revision" ]]; then
    echo "A revisão não corresponde ao patch. Compilação interrompida." >&2
    exit 1
fi
git sparse-checkout init --cone
git sparse-checkout set crates ThirdParty Build Tests
git checkout --detach "$revision"
git apply --check "$root/Support/nitidez.patch"
git apply "$root/Support/nitidez.patch"
echo "Patch aplicado em $checkout"
if [[ "${1:-build}" = --prepare-only ]]; then exit 0; fi
export CARGO_TARGET_DIR="$root/.build/target"
export HP2_ARTIFACT_DIR="$root/.build/artifacts"
export MACOSX_DEPLOYMENT_TARGET=15.0
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-2}"
export CARGO_PROFILE_RELEASE_DEBUG=0
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
mkdir -p "$HP2_ARTIFACT_DIR"
cargo test --release --locked -p hp2-wgpu --lib every_wgsl_shader_parses_and_validates
cargo build --release --locked -p hp2-game
echo "$CARGO_TARGET_DIR/release/hp2_game_rust"
