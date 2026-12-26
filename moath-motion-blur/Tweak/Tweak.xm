#import <UIKit/UIKit.h>
#import "MMBVeil.h"
#import "MMBPrefs.h"
static void MMBReloadPrefs(CFNotificationCenterRef c, void *o, CFStringRef n, const void *obj, CFDictionaryRef info) { [MMBPrefs.shared reload]; }
%hook UIScrollView
- (void)setContentOffset:(CGPoint)offset {
 CGPoint old=self.contentOffset; %orig;
 if (!MMBPrefs.shared.enabled || (!self.isDragging && !self.isDecelerating && !self.isTracking)) return;
 UIView *host=self.superview; if (!host) return;
 [MMBVeil updateInHost:host frame:self.frame delta:CGPointMake(offset.x-old.x,offset.y-old.y)];
}
%end
%hook UIViewController
- (void)presentViewController:(UIViewController *)vc animated:(BOOL)animated completion:(void (^)(void))completion { %orig; if(animated)[MMBVeil pulseInWindow:self.view.window direction:CGPointMake(0,-1)]; }
- (void)dismissViewControllerAnimated:(BOOL)animated completion:(void (^)(void))completion { if(animated)[MMBVeil pulseInWindow:self.view.window direction:CGPointMake(0,1)]; %orig; }
%end
%hook UINavigationController
- (void)pushViewController:(UIViewController *)vc animated:(BOOL)animated { %orig; if(animated)[MMBVeil pulseInWindow:self.view.window direction:CGPointMake(-1,0)]; }
- (UIViewController *)popViewControllerAnimated:(BOOL)animated { UIViewController *r=%orig; if(animated)[MMBVeil pulseInWindow:self.view.window direction:CGPointMake(1,0)]; return r; }
%end
%hook UITabBarController
- (void)setSelectedViewController:(UIViewController *)vc {
 NSUInteger old=self.selectedIndex; %orig; NSUInteger index=self.selectedIndex;
 if(index!=old && old!=NSNotFound && index!=NSNotFound)[MMBVeil pulseInWindow:self.view.window direction:CGPointMake(index>old?-1:1,0)];
}
%end
%ctor {
 @autoreleasepool {
  [MMBPrefs.shared reload];
  CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),NULL,MMBReloadPrefs,(__bridge CFStringRef)MMBPrefsChangedNotification,NULL,CFNotificationSuspensionBehaviorDeliverImmediately);
  %init;
 }
}
