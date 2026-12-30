TARGET := iphone:clang:latest:9.0
ARCHS := armv7 arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = iPadOS15Kit

iPadOS15Kit_FILES = Tweak.x
iPadOS15Kit_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
iPadOS15Kit_LDFLAGS = -Wl,-undefined,dynamic_lookup
iPadOS15Kit_FRAMEWORKS = UIKit QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
