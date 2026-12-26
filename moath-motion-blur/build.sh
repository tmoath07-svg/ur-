#!/usr/bin/env bash
# Deterministic rootless DEB build for MOATH Motion Blur.
#
# Fails with actionable diagnostics when the iOS cross toolchain is missing.
# It never substitutes the host clang for an iOS cross-compiler: on Linux the
# clang under $THEOS/toolchain is required, and an iPhoneOS SDK must exist
# under $THEOS/sdks. Nothing here installs anything on a device.
set -euo pipefail
cd "$(dirname "$0")"

missing=()
THEOS="${THEOS:-$HOME/theos}"
[ -f "$THEOS/makefiles/common.mk" ] || missing+=("Theos not found at $THEOS (set THEOS or install Theos to ~/theos)")

sdk=""
if [ -d "$THEOS/sdks" ]; then
    sdk="$(ls -d "$THEOS"/sdks/iPhoneOS*.sdk 2>/dev/null | sort -V | tail -1 || true)"
fi
[ -n "$sdk" ] || missing+=("no iPhoneOS SDK in $THEOS/sdks (expected e.g. iPhoneOS16.5.sdk; Makefile TARGET is iphone:clang:16.5:15.0)")

toolchain_clang=""
for cand in "$THEOS"/toolchain/*/iphone/bin/clang; do
    [ -x "$cand" ] && toolchain_clang="$cand" && break
done
if [ "$(uname -s)" = "Linux" ] && [ -z "$toolchain_clang" ]; then
    missing+=("no iOS cross clang under $THEOS/toolchain/*/iphone/bin/clang (host clang is not a substitute)")
fi
command -v make >/dev/null || missing+=("make not in PATH")
command -v python3 >/dev/null || missing+=("python3 not in PATH (needed for tests/validate.py)")

if [ "${#missing[@]}" -gt 0 ]; then
    echo "BUILD BLOCKED - missing dependencies:" >&2
    printf '  - %s\n' "${missing[@]}" >&2
    exit 2
fi

echo "== environment =="
echo "host:      $(uname -srm)"
echo "THEOS:     $THEOS"
echo "SDK:       $sdk"
[ -n "$toolchain_clang" ] && echo "clang:     $("$toolchain_clang" --version | head -1) ($toolchain_clang)"
echo "ARCHS:     $(grep '^ARCHS' Makefile)"
echo "scheme:    $(grep '^THEOS_PACKAGE_SCHEME' Makefile)"

echo "== static validation =="
python3 tests/validate.py

echo "== build =="
export THEOS
make clean
make package FINALPACKAGE=1

echo "== package =="
deb="$(ls -t packages/*.deb 2>/dev/null | head -1 || true)"
[ -n "$deb" ] || { echo "BUILD FAILED: no .deb produced in packages/" >&2; exit 1; }
ls -l "$deb"
if command -v sha256sum >/dev/null; then sha256sum "$deb"; fi
if command -v dpkg-deb >/dev/null; then
    dpkg-deb -f "$deb" Package Version Architecture Depends
    echo "-- contents --"
    dpkg-deb -c "$deb"
fi
echo "NOTE: arm64 slice only. arm64e compatibility is NOT proven by this build."
echo "NOTE: package was built, not installed or runtime-tested on a device."
