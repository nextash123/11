#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import "globals.h"
#import "load.h"
#import "imguiload.h"
#import "StreamerModeProtect.h"
#import "../oxorany_include.h"
#import "../Obfuscate.h"
#include "../RequireESP/Runtime.h"
#include "../PanelIdentity.h"
static const void *kAllowTouchKey=&kAllowTouchKey;
static Class customViewClass,handlerClass;
static id __g_handler;
static UIWindow *__g_window;
UIView *renderView=nil;
__struct_MenuContext *__ctx=nullptr;
std::string g_savedKey;
std::string g_savedVersionName="OB56 LOCAL";
int64_t g_versionCreatedTimestamp=0,g_expirationTimestamp=0;
__attribute__((always_inline, visibility("hidden")))
static BOOL customPointInside(id self, SEL _cmd, CGPoint point, UIEvent *event) {
    NSNumber *allowNum = objc_getAssociatedObject(self, kAllowTouchKey);
    BOOL allow = allowNum ? [allowNum boolValue] : NO;
    if (allow) {
        struct objc_super superInfo = { .receiver = self, .super_class = class_getSuperclass(object_getClass(self)) };
        return ((BOOL (*)(struct objc_super *, SEL, CGPoint, UIEvent *))objc_msgSendSuper)(&superInfo, _cmd, point, event);
    } else {
        return NO;
    }
}

__attribute__((always_inline, visibility("hidden")))
static UIView *customHitTest(id self, SEL _cmd, CGPoint point, UIEvent *event) {
    NSNumber *allowNum = objc_getAssociatedObject(self, kAllowTouchKey);
    BOOL allow = allowNum ? [allowNum boolValue] : NO;
    if (allow) {
        struct objc_super superInfo = { .receiver = self, .super_class = class_getSuperclass(object_getClass(self)) };
        return ((UIView * (*)(struct objc_super *, SEL, CGPoint, UIEvent *))objc_msgSendSuper)(&superInfo, _cmd, point, event);
    } else {
        return nil;
    }
}

__attribute__((always_inline, visibility("hidden")))
static void handlerFunc(id self, SEL _cmd, UITapGestureRecognizer *gesture) {
    __ZZeTgkAiCj();
}

__attribute__((visibility("hidden"))) static void __sub_VjQZKjgZ(void);
__attribute__((visibility("hidden"))) static void __sub_TouchGestureInit(UIWindow *w);
__attribute__((visibility("hidden"))) static void __sub_SetupOverlay(void);


static void StartOfflineOverlay() {
    if (__ctx || UIApplication.sharedApplication.applicationState!=UIApplicationStateActive) return;
    UIWindow* window=nil;
    for (UIScene* scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class] || scene.activationState!=UISceneActivationStateForegroundActive) continue;
        for (UIWindow* w in ((UIWindowScene*)scene).windows) if (w.isKeyWindow && !w.hidden) {window=w;break;}
        if (window) break;
    }
    if (!window) return;
    PanelVerifyIdentity();
    extraInfoInstance=[_gVa1KpYoL9xT new];
    [extraInfoInstance KhanhTrinh];
    __sub_SetupOverlay();
    if (__ctx) { __sub_VjQZKjgZ(); PanelOpenChannel(); }
}
__attribute__((constructor)) static void StartOfflinePanel() {
    dispatch_async(dispatch_get_main_queue(), ^{
        customViewClass=objc_allocateClassPair(UIView.class,"FF5656OverlayView",0);
        class_addMethod(customViewClass,@selector(pointInside:withEvent:),(IMP)customPointInside,"B@:{CGPoint=dd}@");
        class_addMethod(customViewClass,@selector(hitTest:withEvent:),(IMP)customHitTest,"@@:{CGPoint=dd}@");
        objc_registerClassPair(customViewClass);
        handlerClass=objc_allocateClassPair(NSObject.class,"FF5656GestureHandler",0);
        class_addMethod(handlerClass,sel_registerName("__func_s8eM9oyg:"),(IMP)handlerFunc,"v@:@");
        objc_registerClassPair(handlerClass);
        [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer* timer){
            StartOfflineOverlay(); if (__ctx) [timer invalidate];
        }];
    });
}
__attribute__((visibility("hidden")))
static void __sub_SetupOverlay(void) {
    UIWindow *window = nil;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *ws = (UIWindowScene *)scene;
        if (ws.activationState != UISceneActivationStateForegroundActive) continue;
        for (UIWindow *w in ws.windows) {
            if (w.isKeyWindow && !w.hidden && CGRectGetWidth(w.frame) > 0) {
                window = w;
                break;
            }
        }
        if (window) break;
    }
    if (!window) return;
    __g_window = window;

    __ctx = (__struct_MenuContext *)calloc(1, sizeof(__struct_MenuContext));

    __ctx->__view_container = [[customViewClass alloc] initWithFrame:__g_window.bounds];
    __ctx->__view_container.backgroundColor = UIColor.clearColor;
    __ctx->__view_container.userInteractionEnabled = NO;
    __ctx->__view_container.multipleTouchEnabled = YES;
    __ctx->__view_container.exclusiveTouch = NO;
    objc_setAssociatedObject(__ctx->__view_container, kAllowTouchKey, @(NO), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    __fn_hideCaptureForView(__ctx->__view_container, StreamerMode);
    __sub_TouchGestureInit(__g_window);
}

__attribute__((visibility("hidden")))
static void __sub_TouchGestureInit(UIWindow *w) {
    __g_handler = [[handlerClass alloc] init];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:__g_handler action:@selector(__func_s8eM9oyg:)];
    tap.numberOfTapsRequired = 2;
    tap.numberOfTouchesRequired = 3;
    [w addGestureRecognizer:tap];
}

__attribute__((visibility("hidden")))
static void __sub_VjQZKjgZ(void) {

    if (!__ctx || !__g_window) return;
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __sub_VjQZKjgZ();
        });
        return;
    }

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
if ([defaults objectForKey:ENCRYPT_NS("StreamerMode")] != nil) {
    StreamerMode = [defaults boolForKey:ENCRYPT_NS("StreamerMode")];
}

    BOOL isOpen = __ctx->__view_controller &&
                  [__ctx->__view_controller.view isDescendantOfView:__ctx->__view_container];

    if (!isOpen) {

        if (__ctx->__view_container.superview != __g_window) {
            [__g_window addSubview:__ctx->__view_container];
        }

        if (renderView) {
            [__g_window bringSubviewToFront:renderView];
        }
        [__g_window bringSubviewToFront:__ctx->__view_container];

 
        objc_setAssociatedObject(__ctx->__view_container, kAllowTouchKey, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        __ctx->__view_container.userInteractionEnabled = YES;

        if (!__ctx->__view_controller) {
            __ctx->__view_controller = [[_m1Bf03WvGkXe alloc] init];
            __ctx->__view_controller.view.frame = UIScreen.mainScreen.bounds;
            __ctx->__view_controller.view.backgroundColor = UIColor.clearColor;
            __ctx->__view_controller.view.userInteractionEnabled = YES;
            __ctx->__view_controller.view.multipleTouchEnabled = YES;
        }


        if (!__ctx->__view_controller.view.superview) {
            [__ctx->__view_container addSubview:__ctx->__view_controller.view];
        }

    } else {

        if (__ctx->__view_controller.view.superview) {
            [__ctx->__view_controller.view removeFromSuperview];
        }

        objc_setAssociatedObject(__ctx->__view_container, kAllowTouchKey, @(NO), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        __ctx->__view_container.userInteractionEnabled = NO;

        if (__ctx->__view_container.superview) {
            [__ctx->__view_container removeFromSuperview];
        }

if (renderView) {
    [__g_window bringSubviewToFront:renderView];
    __fn_hideCaptureForView(renderView, StreamerMode);
}

    }
}

__attribute__((visibility("default"))) extern "C"
void __hidden_symbol_toggleMenu(void) __asm__("_ZZeTgkAiCj");
void __ZZeTgkAiCj(void) {
    __sub_VjQZKjgZ();
}

extern "C" void __hidden_streamproof_refresh(void) __attribute__((visibility("default"))) __asm__("_ZZoxr_fj28dj_4ud93");
void oxr_fj28dj_4ud93(void) {
    if (__ctx && __ctx->__view_container) {
        __fn_hideCaptureForView(__ctx->__view_container, StreamerMode);
    }
if (renderView) {
    __fn_hideCaptureForView(renderView, StreamerMode);
}
}