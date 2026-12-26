# Test log — 2026-12-26

Statuses are separate on purpose: passing one stage does not imply the next.

| Stage | Status | Evidence |
|---|---|---|
| Source-validated | PASS | `python3 moath-motion-blur/tests/validate.py` → `PASS 74 offline source/plist checks` (defaults 50% intensity, filter, rootless Makefiles, frameworks, packaging metadata, PreferenceLoader entry, hook classes) |
| Compiled | PASS | Theos build on Kali (PS4 Slim), see below; tweak + Preferences bundle compiled and linked for arm64 with no compiler warnings |
| Packaged | PASS | `com.moath.motionblur_0.1.0_iphoneos-arm64.deb`, 12,596 bytes, sha256 `c33311f8c4bd43fd11b2231132b766ebe415ec7189dc7c8a20c2509649570351`; contents under `var/jb/...` (rootless) |
| Installed | NOT DONE | Nothing was installed on any phone |
| Runtime-tested | NOT DONE | No SpringBoard injection or in-app runtime test |
| FPS-measured | NOT DONE | No performance measurement |

## Build record (2026-12-26)

- Host: Kali Linux on PS4 Slim, `Linux 7.3.3-Strawberry-General-ThinLTO+ x86_64`
- Command: `THEOS=$HOME/theos bash build.sh` in `moath-motion-blur/`
  (runs validation, then `make clean && make package FINALPACKAGE=1`)
- THEOS: `/home/kali/theos`
- SDK: `/home/kali/theos/sdks/iPhoneOS16.5.sdk` (Makefile `TARGET := iphone:clang:16.5:15.0`)
- Cross clang: `clang version 11.1.0 (L1ghtmann/llvm-project 210562a8)` from
  `$THEOS/toolchain/linux/iphone/bin/clang` — host clang was not used
- `ARCHS = arm64`, `THEOS_PACKAGE_SCHEME = rootless`
- First attempt failed to compile (`MMBVeil.m`: missing `^` block literal in a
  `dispatch_async` call); fixed in source and covered by a validator check.
- Only build notice: XML plists were not optimized (no `plutil`/`ply`/
  `libplist-utils` on the host). No compiler warnings.
- The same `build.sh` on a host without Theos exits 2 and lists the missing
  Theos/SDK/cross-clang instead of falling back to host clang.

## Mach-O inspection

- `MOATHMotionBlur.dylib`: `Mach-O 64-bit arm64 dynamically linked shared
  library`, non-fat, single arm64 slice (`lipo -info`).
- Linked: UIKit, QuartzCore, CoreGraphics, CoreImage, Foundation,
  CoreFoundation, libobjc, libc++, libSystem, `@rpath/CydiaSubstrate`.
- `MOATHMotionBlurPrefs`: arm64, linked UIKit + private Preferences framework.
- **arm64e compatibility is not proven.** The package contains an arm64 slice
  only; A12+ SpringBoard injection normally requires a verified arm64e ABI.

The DEB is a build output and is deliberately not committed to this
repository (`packages/*.deb` is gitignored). Pre-repair IPA/DEB artifacts
remain excluded and must not be installed.
