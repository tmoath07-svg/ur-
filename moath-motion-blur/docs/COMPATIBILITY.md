# Compatibility audit — 2026-12-26

Target context: iPhone15,3 (A16), iOS 27.0 (24A437), development environment Kali Linux on PS4 Slim.

- Terminus is a kernel read/write research primitive, not a jailbreak or tweak installation environment. This project has no exact iPhone15,3 device profile.
- Linux Theos builds can package arm64, but A12+ SpringBoard injection requires a verified arm64e ABI. The prior Linux arm64e output emitted an ABI warning and is not considered verified.
- The tweak uses Core Image CIMotionBlur on short-lived view snapshots. Rendering is throttled to 30 FPS; performance and visual quality are unmeasured.
- The filter names SpringBoard and selected Apple app bundle IDs; it is not universal app coverage.
- SpringBoard app-launch/close/App Switcher hooks are not implemented.
- No kernel exploit or system-file modification is part of this project.
