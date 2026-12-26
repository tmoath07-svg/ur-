#!/usr/bin/env python3
"""Offline source validation only; does not claim an iOS build or runtime test."""
import pathlib, plistlib, sys
root = pathlib.Path(__file__).resolve().parent.parent
failures=[]
required=["Makefile","control","MOATHMotionBlur.plist","Tweak/Tweak.xm","Tweak/MMBVeil.m","Tweak/MMBPrefs.m","Preferences/Makefile","Preferences/Resources/Root.plist"]
for rel in required:
    if not (root/rel).is_file(): failures.append(f"missing {rel}")
for p in root.rglob("*.plist"):
    try:
        with p.open("rb") as f: plistlib.load(f)
    except Exception as e: failures.append(f"plist {p}: {e}")
if failures:
    print("\n".join("FAIL "+x for x in failures)); sys.exit(1)
print("PASS offline source/plist checks (not a compile or device test)")
