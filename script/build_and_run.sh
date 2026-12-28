#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode=${1:-run}
case "$mode" in
    run|--build-only|--debug|--logs|--telemetry|--verify) ;;
    *) echo "Uso: $0 [--build-only|--debug|--logs|--telemetry|--verify]" >&2; exit 2 ;;
esac
bundle="Harry Potter 2 PT-BR.app"
cache="$PWD/.build/SwiftCache"
engine="${HP2_BINARY:-$PWD/.build/target/release/hp2_game_rust}"
stock="${HP2_STOCK_APP:-$HOME/Applications/HarryPotter2.app}/Contents"
portable=${HP2_PORTABLE:-0}
direct=${HP2_DIRECT_CAMPAIGN:-0}
if [[ ! "$portable" =~ ^[01]$ || ! "$direct" =~ ^[01]$ ]]; then
    echo "HP2_PORTABLE e HP2_DIRECT_CAMPAIGN aceitam apenas 0 ou 1." >&2
    exit 2
fi
if [[ ! -x "$stock/MacOS/HarryPotter2" ]]; then
    echo "Instale primeiro a versão indicada no README em ~/Applications/HarryPotter2.app." >&2
    exit 1
fi
version=$(plutil -extract CFBundleShortVersionString raw "$stock/Info.plist")
if [[ "$version" == 0.2.1 && -z "${HP2_BINARY:-}" ]]; then
    echo "Para a v0.2.1, indique o motor filtrado da mesma versão em HP2_BINARY. Consulte o README." >&2
    exit 1
fi
if [[ ! -x "$engine" && -z "${HP2_BINARY:-}" ]]; then ./script/build_engine.sh; fi
if [[ ! -x "$engine" ]] || ! LC_ALL=C grep -aq 'fn material_detail' "$engine"; then
    echo "O executável não contém o filtro. Execute ./script/build_engine.sh." >&2
    exit 1
fi
mkdir -p dist "$cache"
stage=$(mktemp -d "$PWD/dist/stage.XXXXXX")
app="$stage/$bundle"
contents="$app/Contents"
helper="$contents/Helpers/HP2Nitido.app"
mkdir -p "$contents"/{MacOS,Resources} "$helper/Contents"/{MacOS,Resources/fonts,Resources/licenses}
cp Support/Info.plist "$contents/"
if LC_ALL=C grep -aq 'HP2_SPELL_FX' "$engine" && LC_ALL=C grep -aq 'HP2_SMOOTH_POSE' "$engine" && LC_ALL=C grep -aq 'HP2_MATERIAL_DETAIL' "$engine"; then
    plutil -insert HP2VisualMods -bool YES "$contents/Info.plist"
fi
if [[ "$portable" == 1 ]]; then plutil -insert HP2Portable -bool YES "$contents/Info.plist"; fi
if [[ "$direct" == 1 ]]; then plutil -insert HP2DirectCampaign -bool YES "$contents/Info.plist"; fi
swiftc -module-cache-path "$cache" -target arm64-apple-macosx15.0 -O -parse-as-library App/*.swift Services/*.swift Views/*.swift -o "$contents/MacOS/HP2Iniciar"
mkdir "$stage/AppIcon.iconset"
swiftc -module-cache-path "$cache" Support/Icon.swift -o "$stage/Icon"
"$stage/Icon" "$stage/AppIcon.iconset"
iconutil --convert icns "$stage/AppIcon.iconset" --output "$contents/Resources/AppIcon.icns"
# Only the runtime, named fonts and license notices go into the nested app.
cp "$contents/Resources/AppIcon.icns" "$helper/Contents/Resources/"
cp "$engine" "$helper/Contents/MacOS/HarryPotter2"
cp "$stock/Info.plist" "$helper/Contents/"
for f in LICENSE-Liberation.txt LICENSE-NotoSansCJK.txt LiberationMono-Regular.ttf LiberationSans-Bold.ttf LiberationSans-Regular.ttf NotoSansSC-Regular.otf; do
    cp "$stock/Resources/fonts/$f" "$helper/Contents/Resources/fonts/"
done
if [[ "$version" == 0.2.1 ]]; then
    # Legacy binaries link OpenAL dynamically and ship without the preview's license directory.
    if ! otool -L "$engine" | grep -F '@rpath/libopenal.1.dylib' >/dev/null ||
       ! otool -l "$engine" | grep -F 'path @executable_path/../Frameworks ' >/dev/null; then
        echo "Verifique a dependência OpenAL e o rpath do motor v0.2.1." >&2
        exit 1
    fi
    mkdir -p "$helper/Contents/Frameworks"
    cp "$stock/Frameworks/libopenal.1.dylib" "$helper/Contents/Frameworks/"
    codesign --force --sign - "$helper/Contents/Frameworks/libopenal.1.dylib"
    if [[ -n "${HP2_LEGACY_NOTICES:-}" ]]; then
        for f in NOTICE.md RUNTIME-LICENSES.txt SDL2-LICENSE.txt vgmstream-COPYING OpenAL-{COPYING,BSD-3Clause,LICENSE-pffft} objc2-0.6.5-LICENSE.md; do
            cp "$HP2_LEGACY_NOTICES/$f" "$helper/Contents/Resources/licenses/"
        done
    fi
fi
if [[ "$version" != 0.2.1 || -d "$stock/Resources/licenses" ]]; then
    for f in NOTICE.md RUNTIME-LICENSES.txt sadie_h14_LICENSE.txt sadie_h14_provenance.txt; do
        cp "$stock/Resources/licenses/$f" "$helper/Contents/Resources/licenses/"
    done
fi
cp Support/HP2-MIT.txt "$helper/Contents/Resources/licenses/"
plutil -replace CFBundleIdentifier -string local.guilherme.hp2.nitido "$helper/Contents/Info.plist"
plutil -replace CFBundleName -string HP2Nitido "$helper/Contents/Info.plist"
plutil -replace CFBundleDisplayName -string "Harry Potter 2" "$helper/Contents/Info.plist"
cp Support/LEIA-ME.txt "$contents/Resources/"
/usr/bin/zip -Xq "$contents/Resources/Codigo.zip" README.md CHANGELOG.md .gitignore .gitattributes App/*.swift Services/*.swift Views/*.swift Support/{Icon.swift,Info.plist,HP2-MIT.txt,LEIA-ME.txt,nitidez.patch} Support/Magic/* Tests/*.swift docs/icon.png docs/bugs-aprendizados.md script/*.sh .codex/environments/environment.toml
codesign --force --sign - "$helper"
codesign --force --sign - "$app"
codesign --verify --deep --strict --verbose=1 "$app"
if [[ -e "dist/$bundle" ]]; then mv "dist/$bundle" "$stage/prev.app"; fi
mv "$app" "dist/$bundle"
app="$PWD/dist/$bundle"
case "$mode" in
  --build-only) echo "$app" ;;
  --debug) lldb -- "$app/Contents/MacOS/HP2Iniciar" ;;
  --logs) open "$app"; /usr/bin/log stream --info --style compact --predicate 'process == "HP2Iniciar"' ;;
  --telemetry) open "$app"; /usr/bin/log stream --info --style compact --predicate 'subsystem == "local.guilherme.hp2.iniciar"' ;;
  --verify) open "$app"; sleep 2; pgrep -x HP2Iniciar >/dev/null ;;
  run) open "$app" ;;
esac
