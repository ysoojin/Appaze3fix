ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:17.0
THEOS_PACKAGE_SCHEME = roothide
INSTALL_TARGET_PROCESSES = SpringBoard
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = Appaze3fix
Appaze3fix_FILES = Appaze3fix.m
Appaze3fix_FRAMEWORKS = Foundation UIKit AVFoundation
Appaze3fix_CFLAGS = -fobjc-arc
include $(THEOS_MAKE_PATH)/tweak.mk
