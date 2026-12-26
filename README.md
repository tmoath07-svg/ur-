# MOATH Motion Blur

Experimental iOS motion-blur tweak. The imported Theos/Logos source is under `moath-motion-blur/`.

## Current truth
- Source validation passes (74 checks) and the repaired source compiled + packaged as a rootless arm64 DEB on Kali on 2026-12-26 (see `moath-motion-blur/docs/TEST_LOG.md`). arm64e compatibility is not proven.
- No iPhone runtime test or SpringBoard injection test has been completed.
- Pre-repair IPA/DEB artifacts are deliberately excluded; do not install them.
- Target context: iPhone15,3 (A16/arm64e), iOS 27.0 (24A437). Compatibility must be established, not assumed.
- Current implementation covers scroll, present/dismiss, navigation push/pop, and tab selection. SpringBoard app-launch/close and App Switcher hooks are not implemented.

## Validate
```sh
python3 moath-motion-blur/tests/validate.py
```
Static source/plist validation only; not a compile or device test.

## Build on Kali
```sh
cd moath-motion-blur
THEOS="$HOME/theos" bash build.sh
```
`build.sh` validates first, then fails with actionable diagnostics if Theos,
the iPhoneOS SDK, or the iOS cross clang is missing; it never substitutes
host clang.
Inspect the toolchain, SDK, Mach-O slices, and linked frameworks before treating any package as usable. Do not claim arm64e compatibility without ABI proof.

## Muse task
Read and execute `MUSE_TASK.md`; commit actual fixes and test evidence.
