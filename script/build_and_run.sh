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
stock="$HOME/Applications/HarryPotter2.app/Contents"
if [[ ! -x "$stock/MacOS/HarryPotter2" ]]; then
    echo "Instale primeiro a versão indicada no README em ~/Applications/HarryPotter2.app." >&2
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
cp -R Support/{en,pt-BR}.lproj "$contents/Resources/"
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
for f in NOTICE.md RUNTIME-LICENSES.txt sadie_h14_LICENSE.txt sadie_h14_provenance.txt; do
    cp "$stock/Resources/licenses/$f" "$helper/Contents/Resources/licenses/"
done
cp Support/HP2-MIT.txt "$helper/Contents/Resources/licenses/"
plutil -replace CFBundleIdentifier -string local.guilherme.hp2.nitido "$helper/Contents/Info.plist"
plutil -replace CFBundleName -string HP2Nitido "$helper/Contents/Info.plist"
plutil -replace CFBundleDisplayName -string "Harry Potter 2" "$helper/Contents/Info.plist"
cp Support/{LEIA-ME,README-EN}.txt "$contents/Resources/"
/usr/bin/zip -Xq "$contents/Resources/Codigo.zip" README.md .gitignore .gitattributes App/*.swift Services/*.swift Views/*.swift Support/{Icon.swift,Info.plist,HP2-MIT.txt,LEIA-ME.txt,README-EN.txt,nitidez.patch} Support/*.lproj/*.strings Tests/*.swift docs/icon.png docs/*.md script/*.sh .codex/environments/environment.toml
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
