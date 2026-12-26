# Status

- Source imported from the owner-provided repaired archive on 2026-12-26.
- The implementation is experimental.
- Static validation passes (74 checks) and is not a compile.
- The repaired source compiled and packaged as a rootless arm64 DEB on Kali on 2026-12-26; see TEST_LOG.md. The DEB is not committed.
- No iPhone installation, SpringBoard injection, runtime compatibility, or FPS test has been completed.
- The old pre-repair IPA and DEB are intentionally excluded from this repository.
- Current hook coverage: scroll, UIViewController present/dismiss, UINavigationController push/pop, UITabBarController selection.
- SpringBoard app launch/close and App Switcher hooks are not implemented.
