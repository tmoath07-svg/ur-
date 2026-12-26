# MUSE_TASK — Execute, do not just advise

You have permission from the repository owner to work on this repository and commit implementation changes. Do not stop after writing a plan.

## Goal
Repair and complete the imported MOATH Motion Blur Theos/Logos tweak while preserving the existing architecture and source. Target moderate directional motion blur, default intensity 50%.

## Required workflow
1. Read all files under `moath-motion-blur/`, especially `AGENTS.md`, README, Makefiles, Tweak sources, Preferences, and docs.
2. Audit every source/build/config file. Preserve existing code where possible; make focused fixes, not a rewrite.
3. Run `python3 moath-motion-blur/tests/validate.py`; expand it to test every relevant plist/default/filter/framework requirement.
4. Inspect Theos Makefiles, Logos hooks, PreferenceLoader bundle, rootless packaging paths, framework links, plist filters, and packaging metadata.
5. Make the Kali build reproducible. Detect missing tools/SDK explicitly; never substitute host clang for an iOS cross-compiler.
6. If possible, build the rootless DEB in a compatible environment. Record exact toolchain, SDK, architectures, commands, warnings, and outputs.
7. Inspect generated Mach-O architectures and linked frameworks. Do not claim arm64e compatibility unless ABI/toolchain proves it.
8. Expand hooks only where APIs and target classes can be verified. Do not guess private SpringBoard classes or claim universal system coverage.
9. Update docs and TEST_LOG with separate statuses: source-validated, compiled, packaged, installed, runtime-tested, FPS-measured.
10. Commit actual code changes and a concise test report. Return commit SHA and changed-file list.

## Hard constraints
- Never install anything on the owner's phone or perform device-side changes.
- Never claim build, installation, injection, iOS 27 compatibility, or performance success unless logs prove it.
- Do not fabricate an IPA/DEB or reuse stale pre-repair artifacts as new outputs.
- App-local sideload injection is limited to its host app; it is not a system tweak.
- Preserve project structure and default intensity of 50%.
- Finish all independent work before reporting a blocker.

## Definition of done
- Static validation passes.
- Build scripts are deterministic and fail with actionable diagnostics.
- Build is attempted in a compatible environment or exact missing dependency is documented.
- Documentation matches test evidence.
- Changes are committed, not merely suggested.
