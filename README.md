# MOATH Motion Blur

Experimental iOS motion-blur tweak and an app-local demo. The original source is preserved under `moath-motion-blur/` and `moath-motion-blur-demo/`.

## Current truth
- Source-level checks are available; they are not a successful iOS compile.
- No iPhone runtime test or SpringBoard injection test has been completed.
- Do not install the retained pre-repair IPA/DEB artifacts.
- Target context: iPhone15,3 (A16/arm64e), iOS 27.0 (24A437). Compatibility must be established, not assumed.
- Current implementation covers scroll, present/dismiss, navigation push/pop, and tab selection. It does not yet implement SpringBoard app-launch/close or App Switcher hooks.

## Project map
- `moath-motion-blur/`: Theos/Logos rootless tweak and PreferenceLoader bundle.
- `moath-motion-blur-demo/`: standalone demo with app-local Objective-C swizzling; affects that app only.
- `MUSE_TASK.md`: execution brief for Muse.

## Validation
```sh
python3 moath-motion-blur/tests/validate.py
```
This is static source/plist validation only.

## Build on Kali
```sh
cd moath-motion-blur
export THEOS="$HOME/theos"
make clean package FINALPACKAGE=1
```
A build is only valid if the toolchain/SDK are compatible and the resulting Mach-O slices and dependencies are inspected. Report failures honestly.
