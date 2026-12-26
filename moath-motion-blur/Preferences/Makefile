TARGET := iphone:clang:16.5:15.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = rootless
include $(THEOS)/makefiles/common.mk
BUNDLE_NAME = MOATHMotionBlurPrefs
MOATHMotionBlurPrefs_FILES = MMBRootListController.m
MOATHMotionBlurPrefs_CFLAGS = -fobjc-arc
MOATHMotionBlurPrefs_FRAMEWORKS = UIKit
MOATHMotionBlurPrefs_PRIVATE_FRAMEWORKS = Preferences
MOATHMotionBlurPrefs_INSTALL_PATH = /Library/PreferenceBundles
include $(THEOS_MAKE_PATH)/bundle.mk
