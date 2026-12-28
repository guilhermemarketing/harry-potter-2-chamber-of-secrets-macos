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
git apply --check "$root/Support/Magic/preview.patch"
git apply "$root/Support/Magic/preview.patch"
cp "$root"/Support/Magic/{wand,orb,impact}.png "$root/Support/Magic/spell_fx.rs" crates/hp2-wgpu/src/
cp "$root/Support/Magic/pose.rs" crates/hp2-engine/src/
echo "Patches aplicados em $checkout"
if [[ "${1:-build}" = --prepare-only ]]; then exit 0; fi
export CARGO_TARGET_DIR="$root/.build/target"
export HP2_ARTIFACT_DIR="$root/.build/artifacts"
export MACOSX_DEPLOYMENT_TARGET=15.0
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-2}"
export CARGO_PROFILE_RELEASE_DEBUG=0
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
mkdir -p "$HP2_ARTIFACT_DIR"
for test in 'hp2-wgpu isolated_effects' 'hp2-wgpu every_wgsl_shader_parses_and_validates' 'hp2-engine visual_pose_keeps_root_and_resets_after_a_cut'; do
    cargo test --release --locked -p "${test%% *}" --lib "${test#* }" | tee "$HP2_ARTIFACT_DIR/${test#* }.log"
    grep -q '1 passed' "$HP2_ARTIFACT_DIR/${test#* }.log"
done
cargo build --release --locked -p hp2-game
echo "$CARGO_TARGET_DIR/release/hp2_game_rust"
