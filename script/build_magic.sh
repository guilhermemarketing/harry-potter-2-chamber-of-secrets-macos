#!/bin/bash
# Optional visual modules for the legacy native macOS engine.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
stock="${HP2_STOCK_APP:-$HOME/Applications/HarryPotter2.app}"
sdl="${SDL2_CONFIG:-/opt/homebrew/opt/sdl2/bin/sdl2-config}"
if [[ ! -x "$sdl" || "$("$sdl" --version)" != 2.32.10 ]]; then
    echo "Set SDL2_CONFIG to sdl2-config from SDL 2.32.10 with static libraries." >&2
    exit 1
fi
if [[ ! -f "$stock/Contents/Frameworks/libopenal.1.dylib" || "$(plutil -extract CFBundleShortVersionString raw "$stock/Contents/Info.plist")" != 0.2.1 ]]; then
    echo "Set HP2_STOCK_APP to the v0.2.1 HarryPotter2.app." >&2
    exit 1
fi
work="${HP2_BUILD_ROOT:-$root/.build/magic}"
mkdir -p "$work"
work="$(cd "$work" && pwd)"
export CARGO_TARGET_DIR="$work/target" HP2_ARTIFACT_DIR="$work/artifacts"
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-2}" MACOSX_DEPLOYMENT_TARGET=15.0
export CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=debuginfo
mkdir -p "$HP2_ARTIFACT_DIR"
engine="$(mktemp -d "$work/engine.XXXXXXXX")"
git clone --filter=blob:none --depth 1 --single-branch -b v0.2.1 --no-checkout https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc.git "$engine"
cd "$engine"
[[ "$(git rev-parse HEAD)" == 1055e4d9e91e7abaebd6b879172aecab8e8051e1 ]] || { echo "Unexpected engine revision" >&2; exit 1; }
git sparse-checkout init --cone
git sparse-checkout set crates ThirdParty Build Tests
git checkout --detach HEAD
git apply "$root/Support/nitidez.patch"
git apply "$root/Support/Magic/visuals.patch"
cp "$root"/Support/Magic/{wand,orb,impact}.png "$root/Support/Magic/spell_fx.rs" crates/hp2-wgpu/src/
cp "$root/Support/Magic/pose.rs" crates/hp2-engine/src/
if [[ "${1:-}" == --prepare-only ]]; then echo "$engine"; exit 0; fi
for test in 'hp2-wgpu isolated_effects' 'hp2-wgpu every_wgsl_shader_parses_and_validates' 'hp2-engine visual_pose_keeps_root_and_resets_after_a_cut'; do
    cargo test --release --locked -p "${test%% *}" --lib "${test#* }" | tee "$HP2_ARTIFACT_DIR/${test#* }.log"
    grep -q '1 passed' "$HP2_ARTIFACT_DIR/${test#* }.log"
done
read -ra libs <<< "$("$sdl" --static-libs)"
args=()
for lib in "${libs[@]}"; do args+=("-Clink-arg=$lib"); done
cargo rustc --locked --release -p hp2-game --bin hp2_game_rust -- "${args[@]}" \
    "-Clink-arg=$stock/Contents/Frameworks/libopenal.1.dylib" -Clink-arg=-Wl,-rpath,@executable_path/../Frameworks \
    -larchive -lz -lbz2 -llzma -lframework=UniformTypeIdentifiers -lframework=QuartzCore \
    -lframework=CoreGraphics -lframework=Metal -lframework=Foundation -lframework=CoreFoundation \
    -lframework=AppKit -lframework=CoreText -lobjc -liconv
echo "$CARGO_TARGET_DIR/release/hp2_game_rust"
