TARGET := iphone:clang:16.5:15.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = MOATHMotionBlur
MOATHMotionBlur_FILES = Tweak/Tweak.xm Tweak/MMBVeil.m Tweak/MMBPrefs.m
MOATHMotionBlur_CFLAGS = -fobjc-arc -ITweak -Wall
MOATHMotionBlur_FRAMEWORKS = UIKit QuartzCore CoreGraphics CoreImage
include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += Preferences
include $(THEOS_MAKE_PATH)/aggregate.mk
