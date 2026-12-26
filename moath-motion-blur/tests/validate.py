#!/usr/bin/env python3
"""Offline source validation only; does not claim an iOS build or runtime test.

Checks the invariants the tweak depends on: required files, plist validity,
preference defaults (enabled, intensity 0.5, sensitivity 0.5) agreeing across
Root.plist / MMBPrefs / restoreDefaults, the injection filter, Theos
Makefile settings (rootless, arch, frameworks), packaging metadata, and the
PreferenceLoader entry pointing at real bundle resources.
"""
import pathlib
import plistlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
checks = 0
failures = []


def check(cond, msg):
    global checks
    checks += 1
    if not cond:
        failures.append(msg)


def read(rel):
    p = root / rel
    return p.read_text(errors="replace") if p.is_file() else ""


def code_only(text):
    """Drop // comment lines so prose mentioning a banned API is not a hit."""
    return "\n".join(l for l in text.splitlines() if not l.strip().startswith("//"))


def load_plist(rel):
    with (root / rel).open("rb") as f:
        return plistlib.load(f)


# --- required files -------------------------------------------------------
required = [
    "Makefile", "control", "MOATHMotionBlur.plist", "build.sh",
    "Tweak/Tweak.xm", "Tweak/MMBVeil.h", "Tweak/MMBVeil.m",
    "Tweak/MMBPrefs.h", "Tweak/MMBPrefs.m",
    "Preferences/Makefile", "Preferences/MMBRootListController.h",
    "Preferences/MMBRootListController.m",
    "Preferences/Resources/Info.plist", "Preferences/Resources/Root.plist",
    "layout/Library/PreferenceLoader/Preferences/MOATHMotionBlurPrefs.plist",
]
for rel in required:
    check((root / rel).is_file(), f"missing {rel}")

# --- every plist parses ---------------------------------------------------
plists = {}
for p in sorted(root.rglob("*.plist")):
    try:
        with p.open("rb") as f:
            plists[str(p.relative_to(root))] = plistlib.load(f)
    except Exception as e:  # noqa: BLE001 - report any parse failure
        check(False, f"plist {p.relative_to(root)}: {e}")

# --- no stale build artifacts committed ----------------------------------
for pat in ("*.deb", "*.ipa", "*.dylib"):
    for p in root.rglob(pat):
        check(False, f"build artifact in repo: {p.relative_to(root)}")

# --- preference defaults agree everywhere --------------------------------
root_plist = plists.get("Preferences/Resources/Root.plist", {})
specs = {i.get("key"): i for i in root_plist.get("items", []) if i.get("key")}
for key, default in (("enabled", True), ("intensity", 0.5), ("sensitivity", 0.5)):
    spec = specs.get(key, {})
    check(spec.get("default") == default,
          f"Root.plist {key} default != {default!r} (got {spec.get('default')!r})")
    check(spec.get("defaults") == "com.moath.motionblur",
          f"Root.plist {key} defaults domain != com.moath.motionblur")
    check(spec.get("PostNotification") == "com.moath.motionblur/prefsChanged",
          f"Root.plist {key} PostNotification mismatch")
for key in ("intensity", "sensitivity"):
    spec = specs.get(key, {})
    check(spec.get("min") == 0 and spec.get("max") == 1,
          f"Root.plist {key} slider range != 0..1")

prefs_m = read("Tweak/MMBPrefs.m")
check("CFPreferencesCopyAppValue" in prefs_m,
      "MMBPrefs must read via CFPreferencesCopyAppValue (cfprefsd domain)")
check("persistentDomainForName:" not in code_only(prefs_m),
      "MMBPrefs must not use NSUserDefaults persistentDomainForName:")
check(prefs_m.count(": 0.5") >= 2, "MMBPrefs fallback defaults must be 0.5/0.5")
check("MIN(1.0, MAX(0.0," in prefs_m, "MMBPrefs must clamp intensity/sensitivity")

controller_m = read("Preferences/MMBRootListController.m")
check("CFPreferencesSetAppValue" in controller_m,
      "restoreDefaults must write via CFPreferencesSetAppValue")
check("setPersistentDomain:" not in code_only(controller_m),
      "restoreDefaults must not use setPersistentDomain:")
check('@"intensity": @0.5' in controller_m and '@"sensitivity": @0.5' in controller_m,
      "restoreDefaults defaults must be intensity/sensitivity 0.5")

# --- injection filter ------------------------------------------------------
filt = plists.get("MOATHMotionBlur.plist", {}).get("Filter", {})
bundles = filt.get("Bundles", [])
check("com.apple.springboard" in bundles, "filter must include SpringBoard")
check(len(bundles) == len(set(bundles)), "filter bundles contain duplicates")
check(all(b.startswith("com.apple.") for b in bundles),
      "filter bundles must be explicit bundle IDs (no universal claim)")

# --- Makefiles -------------------------------------------------------------
mk = read("Makefile")
check("THEOS_PACKAGE_SCHEME = rootless" in mk, "Makefile must be rootless")
check(re.search(r"^ARCHS = arm64$", mk, re.M) is not None,
      "Makefile ARCHS must be exactly arm64 (arm64e ABI is not proven)")
for fw in ("UIKit", "QuartzCore", "CoreGraphics", "CoreImage"):
    check(fw in mk, f"Makefile missing framework {fw}")
for src in ("Tweak/Tweak.xm", "Tweak/MMBVeil.m", "Tweak/MMBPrefs.m"):
    check(src in mk, f"Makefile missing source {src}")
check("-fobjc-arc" in mk, "Makefile must build with ARC")
check("SUBPROJECTS += Preferences" in mk, "Makefile must build Preferences")

pmk = read("Preferences/Makefile")
check("THEOS_PACKAGE_SCHEME = rootless" in pmk, "Preferences Makefile must be rootless")
check("MOATHMotionBlurPrefs_PRIVATE_FRAMEWORKS = Preferences" in pmk,
      "Preferences Makefile must link private Preferences framework")
check("MOATHMotionBlurPrefs_INSTALL_PATH = /Library/PreferenceBundles" in pmk,
      "Preferences bundle install path mismatch")
check("-fobjc-arc" in pmk, "Preferences Makefile must build with ARC")
check(re.search(r"^ARCHS = arm64$", pmk, re.M) is not None,
      "Preferences Makefile ARCHS must match tweak (arm64)")

# --- packaging metadata ----------------------------------------------------
control = read("control")
fields = dict(re.findall(r"^([A-Za-z-]+):\s*(.+)$", control, re.M))
check(fields.get("Package") == "com.moath.motionblur", "control Package mismatch")
check(fields.get("Architecture") == "iphoneos-arm64",
      "control Architecture must be iphoneos-arm64 for rootless")
check("preferenceloader" in fields.get("Depends", ""),
      "control must depend on preferenceloader")
check(bool(fields.get("Version")), "control missing Version")

info = plists.get("Preferences/Resources/Info.plist", {})
check(info.get("CFBundleIdentifier") == "com.moath.motionblur.prefs",
      "Info.plist bundle id mismatch")
check(info.get("CFBundleExecutable") == "MOATHMotionBlurPrefs",
      "Info.plist executable must match BUNDLE_NAME")
check(info.get("NSPrincipalClass") == "MMBRootListController",
      "Info.plist principal class mismatch")
check(info.get("CFBundlePackageType") == "BNDL", "Info.plist package type != BNDL")

entry = plists.get(
    "layout/Library/PreferenceLoader/Preferences/MOATHMotionBlurPrefs.plist", {}
).get("entry", {})
check(entry.get("bundle") == "MOATHMotionBlurPrefs",
      "PreferenceLoader entry bundle mismatch")
check(entry.get("detail") == "MMBRootListController",
      "PreferenceLoader entry detail mismatch")
if "icon" in entry:
    check((root / "Preferences/Resources" / entry["icon"]).is_file(),
          f"PreferenceLoader icon {entry['icon']} missing from Resources")

# --- hooks cover only verified public classes ------------------------------
tweak = read("Tweak/Tweak.xm")
for cls in ("UIScrollView", "UIViewController", "UINavigationController",
            "UITabBarController"):
    check(f"%hook {cls}" in tweak, f"Tweak.xm missing %hook {cls}")
check("setSelectedViewController:" in tweak,
      "tab hook must use setSelectedViewController: (tab taps)")
check("SB" not in tweak.replace("SpringBoard", ""),
      "Tweak.xm must not guess private SpringBoard classes")

veil = read("Tweak/MMBVeil.m")
check("CIMotionBlur" in veil, "MMBVeil must use CIMotionBlur")
check("atan2(-self.motionDelta.y" in veil,
      "MMBVeil blur angle must flip UIKit y for Core Image")
check("prefs.intensity<=0.01" in veil, "intensity 0 must disable the veil")
check("dispatch_get_main_queue(),{" not in veil,
      "dispatch_async blocks need the ^ block literal")

# --- build script ----------------------------------------------------------
build = read("build.sh")
check("THEOS" in build and "sdks" in build,
      "build.sh must detect THEOS and SDK explicitly")
check("FINALPACKAGE=1" in build, "build.sh must build FINALPACKAGE=1")

if failures:
    print("\n".join("FAIL " + x for x in failures))
    print(f"{len(failures)} failure(s) across {checks} checks")
    sys.exit(1)
print(f"PASS {checks} offline source/plist checks (not a compile or device test)")
