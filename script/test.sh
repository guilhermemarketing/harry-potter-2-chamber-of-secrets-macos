#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build/SwiftCache
cache="$PWD/.build/SwiftCache"
export TMPDIR="$(mktemp -d "$PWD/.build/test.XXXXXXXX")"
for file in script/*.sh; do bash -n "$file"; done
plutil -lint Support/Info.plist
swiftc -module-cache-path "$cache" -target arm64-apple-macosx15.0 -parse-as-library -typecheck App/*.swift Services/*.swift Views/*.swift
swiftc -module-cache-path "$cache" -target arm64-apple-macosx15.0 -parse-as-library Services/*.swift Tests/RemovalTest.swift -o "$TMPDIR/RemovalTest"
"$TMPDIR/RemovalTest"
swiftc -module-cache-path "$cache" -target arm64-apple-macosx15.0 -parse-as-library Services/LauncherLanguage.swift Tests/LanguageTest.swift -o "$TMPDIR/LanguageTest"
"$TMPDIR/LanguageTest"
swiftc -module-cache-path "$cache" -target arm64-apple-macosx15.0 -parse-as-library Services/*.swift Tests/CampaignTest.swift -o "$TMPDIR/CampaignTest"
"$TMPDIR/CampaignTest"
