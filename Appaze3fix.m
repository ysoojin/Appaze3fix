#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>
#import <math.h>
@interface UIApplication (AFPrivate)
- (id)_accessibilityFrontMostApplication;
@end
@interface NSObject (AFPrivate)
- (NSString *)bundleIdentifier;
+ (instancetype)sharedInstance;
+ (instancetype)sharedAVSystemController;
- (BOOL)isUserLocked;
- (void)unlock;
- (BOOL)getVolume:(float *)volume forCategory:(NSString *)category;
- (BOOL)setVolumeTo:(float)volume forCategory:(NSString *)category;
@end
static NSString *path(void) {
    return [NSHomeDirectory() stringByAppendingPathComponent:@"Library/Preferences/com.ysoojin.appaze3fix.snapshot.plist"];
}
static id audio(void) {
    Class c = objc_getClass("AVSystemController");
    if ([c respondsToSelector:@selector(sharedAVSystemController)]) return [c sharedAVSystemController];
    return nil;
}
static BOOL valid(float v) { return isfinite(v) && v >= 0 && v <= 1; }
static BOOL home(void) {
    UIApplication *app = [UIApplication sharedApplication];
    if (![app respondsToSelector:@selector(_accessibilityFrontMostApplication)]) return NO;
    id front = [app _accessibilityFrontMostApplication];
    if (!front) return YES;
    return [front respondsToSelector:@selector(bundleIdentifier)] && [[front bundleIdentifier] isEqualToString:@"com.apple.springboard"];
}
static void save(void) {
    if (!home()) return;
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    float b = UIScreen.mainScreen.brightness;
    if (valid(b)) d[@"brightness"] = @(b);
    id a = audio(); float v = -1;
    if ([a respondsToSelector:@selector(getVolume:forCategory:)] && [a getVolume:&v forCategory:@"Audio/Video"] && valid(v)) d[@"volume"] = @(v);
    if (d.count) [d writeToFile:path() atomically:YES];
}
static void restore(void) {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:path()];
    NSNumber *v = d[@"volume"], *b = d[@"brightness"];
    id a = audio();
    if (v && valid(v.floatValue) && [a respondsToSelector:@selector(setVolumeTo:forCategory:)]) [a setVolumeTo:v.floatValue forCategory:@"Audio/Video"];
    if (b && valid(b.floatValue)) UIScreen.mainScreen.brightness = b.floatValue;
    Class c = objc_getClass("SBOrientationLockManager");
    id m = [c respondsToSelector:@selector(sharedInstance)] ? [c sharedInstance] : nil;
    if ([m respondsToSelector:@selector(isUserLocked)] && [m respondsToSelector:@selector(unlock)] && [m isUserLocked]) [m unlock];
}
static NSTimer *timer;
__attribute__((constructor)) static void start(void) {
    @autoreleasepool {
        if (![[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) return;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3*NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            restore();
            timer = [NSTimer scheduledTimerWithTimeInterval:0.75 repeats:YES block:^(NSTimer *t) { save(); }];
        });
    }
}
