# MOATH Motion Blur

Experimental iOS motion-blur tweak. The imported Theos/Logos source is under `moath-motion-blur/`.

## Current truth
- Source-level checks are available; they are not a successful iOS compile.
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
export THEOS="$HOME/theos"
make clean package FINALPACKAGE=1
```
Inspect the toolchain, SDK, Mach-O slices, and linked frameworks before treating any package as usable. Do not claim arm64e compatibility without ABI proof.

## Muse task
Read and execute `MUSE_TASK.md`; commit actual fixes and test evidence.
