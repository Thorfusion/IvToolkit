#!/usr/bin/env bash
set -euo pipefail

# Read values as data. Never execute a checked-in properties file.
property() {
    sed -n "s/^$1=//p" "$2" | tr -d '\r'
}

fail() {
    echo "$1" >&2
    exit 1
}

version=$(property mod_version gradle.properties)
mc=$(property minecraft_version gradle.properties)
[[ "$version" =~ ^[0-9][a-zA-Z0-9._-]*$ && "$mc" == 1.7.10 ]] || fail 'Invalid Minecraft or mod version.'
[[ "$RELEASE_TAG" == "$version" ]] || fail "The release tag must match mod_version ($version)."

channel=$(property release_type release.properties)
case "$channel" in
    stable) channel=release ;;
    beta|alpha) ;;
    *) fail 'Set release_type to stable, beta or alpha in release.properties.' ;;
esac

cf=$(property curseforge_id release.properties)
mr=$(property modrinth_id release.properties)
[[ -z "$cf" || "$cf" =~ ^[1-9][0-9]*$ ]] || fail 'Use a numeric CurseForge project ID or leave it blank.'
[[ -z "$mr" || "$mr" =~ ^[a-zA-Z0-9]+$ ]] || fail 'Use a Modrinth project ID or leave it blank.'

prefix="build/libs/IvToolkit-$version"
for suffix in .jar -dev.jar -sources.jar; do
    [[ -s "$prefix$suffix" ]] || fail "Missing release file $prefix$suffix."
done

{
    echo "prefix=$prefix"
    echo "minecraft_version=$mc"
    echo "channel=$channel"
    echo "curseforge_id=$cf"
    echo "modrinth_id=$mr"
} >> "$GITHUB_OUTPUT"
