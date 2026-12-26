# MUSE_TASK — Execute, do not just advise

You have permission from the repository owner to work on this repository and commit your implementation. Do not stop after writing a plan or repeating the README.

## Goal
Repair and complete MOATH Motion Blur while preserving the existing architecture and source. The intended visual effect is moderate directional motion blur (default intensity 50%) during iOS interface movement.

## Required workflow
1. Read the entire repository, especially `moath-motion-blur/AGENTS.md`, both READMEs, and `docs/`.
2. Audit every source/build/config file. Preserve existing code where possible; make focused fixes, not a rewrite.
3. Run `python3 moath-motion-blur/tests/validate.py` and fix all failures.
4. Inspect Theos Makefiles, Logos hooks, PreferenceLoader bundle, rootless packaging paths, framework links, plist filters, and build scripts.
5. Make the Kali build reproducible. Detect missing tools/SDK explicitly; do not silently substitute host clang for an iOS cross-compiler.
6. Add automated source checks for every fix. If possible, build both the rootless DEB and app-local demo IPA in a compatible environment. Record exact toolchain, SDK, architectures, commands, and outputs.
7. Inspect generated Mach-O architectures and linked frameworks. Do not claim arm64e compatibility unless the ABI/toolchain proves it.
8. Expand hooks only where public/runtime APIs can be verified. Do not guess private SpringBoard class names or claim universal system coverage.
9. Update docs and TEST_LOG with separate statuses: source-validated, compiled, packaged, installed, runtime-tested, FPS-measured.
10. Commit the actual code changes and a concise test report. Provide commit SHA and changed-file list.

## Hard constraints
- Never install anything on the owner's phone or perform device-side changes.
- Never claim a build, installation, injection, iOS 27 compatibility, or performance test succeeded unless the logs prove it.
- Do not use the stale `*.pre-repair` IPA/DEB artifacts as outputs. They are reference-only.
- Sideloaded app-local injection affects only the demo app; it is not a system tweak.
- Preserve the original project structure and default intensity of 50%.
- If a blocker needs a human/device action, finish all independent work first and report the single exact blocker.

## Definition of done
- Static validation passes.
- Build scripts are deterministic and fail with actionable diagnostics.
- Theos package and demo IPA build are attempted in a compatible environment, or the precise missing dependency is documented.
- No false claims; docs match actual test evidence.
- Changes are committed, not merely suggested.
