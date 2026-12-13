ARCHS = arm64 arm64e
TARGET := iphone:clang:16.5:15.0
INSTALL_TARGET_PROCESSES = VideoStar

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = VDSTool

VDSTool_FILES = Sources/Tweak.xm Sources/VDSMenuView.m Sources/VDSMacroManager.m
VDSTool_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-variable
VDSTool_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore Photos AVFoundation Metal
VDSTool_PRIVATE_FRAMEWORKS = 

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 VideoStar || true"
