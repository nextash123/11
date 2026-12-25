TARGET := iphone:clang:latest:15.0
ARCHS = arm64
DEBUG = 0
FINALPACKAGE = 1
include $(THEOS)/makefiles/common.mk
LIBRARY_NAME = FFPanel5656
FFPanel5656_FILES = Esp_Full.mm menu.mm AppLanguage.cpp AppLanguage.mm \
 load/load.mm load/imguiload.mm load/StreamerModeProtect.mm \
 RequireESP/AddressResolver.mm RequireESP/Runtime.mm PanelIdentity.cpp PanelChannel.mm \
 LIB/IMGUI/imgui.cpp LIB/IMGUI/imgui_draw.cpp LIB/IMGUI/imgui_tables.cpp \
 LIB/IMGUI/imgui_widgets.cpp LIB/IMGUI/imgui_impl_metal.mm
FFPanel5656_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics CoreText Metal MetalKit
FFPanel5656_CCFLAGS = -std=c++17 -fno-rtti -fvisibility=hidden -fstack-protector-strong -DNDEBUG
FFPanel5656_CFLAGS = -fobjc-arc -I. -Wno-deprecated-declarations -Wno-unused-variable -Wno-unused-value -Wno-unused-function
include $(THEOS_MAKE_PATH)/library.mk
