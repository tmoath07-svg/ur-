#import "MMBVeil.h"
#import "MMBPrefs.h"
#import <QuartzCore/QuartzCore.h>
#import <CoreImage/CoreImage.h>
#import <objc/runtime.h>
#import <math.h>
static const CGFloat kMaxRadius=24.0;
static const CFTimeInterval kRenderInterval=1.0/30.0;
static char kVeilKey;
@interface MMBVeil ()
@property(nonatomic,strong) UIImageView *blurImageView;
@property(nonatomic,strong) CADisplayLink *link;
@property(nonatomic) CGFloat shownRadius;
@property(nonatomic) CGPoint motionDelta;
@property(nonatomic) CGRect sourceFrame;
@property(nonatomic) CFTimeInterval lastMotionTime;
@property(nonatomic) CFTimeInterval lastRenderTime;
@end
@implementation MMBVeil
- (instancetype)initWithFrame:(CGRect)frame {
 if((self=[super initWithFrame:frame])) {
  self.userInteractionEnabled=NO; self.accessibilityElementsHidden=YES;
  self.backgroundColor=UIColor.clearColor;
  _blurImageView=[[UIImageView alloc]initWithFrame:self.bounds];
  _blurImageView.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
  _blurImageView.contentMode=UIViewContentModeScaleToFill;
  _blurImageView.clipsToBounds=YES; _blurImageView.userInteractionEnabled=NO;
  [self addSubview:_blurImageView]; self.hidden=YES; self.alpha=0.0;
 }
 return self;
}
- (void)didMoveToWindow { [super didMoveToWindow]; if(!self.window)[self stopAndClear]; }
- (void)startLink {
 if(self.link)return;
 self.link=[CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
 [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}
- (void)stopAndClear {
 [self.link invalidate]; self.link=nil; self.hidden=YES; self.alpha=0.0;
 self.blurImageView.image=nil; self.shownRadius=0.0;
}
- (void)removeFromSuperview { [self stopAndClear]; [super removeFromSuperview]; }
- (void)renderSnapshotWithRadius:(CGFloat)radius {
 UIView *host=self.superview;
 if(!host||!host.window||CGRectIsEmpty(self.bounds))return;
 BOOL wasHidden=self.hidden; self.hidden=YES;
 UIGraphicsBeginImageContextWithOptions(host.bounds.size,NO,1.0);
 BOOL drew=[host drawViewHierarchyInRect:host.bounds afterScreenUpdates:NO];
 UIImage *snapshot=UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
 self.hidden=wasHidden;
 if(!drew||!snapshot.CGImage)return;
 CIImage *input=[CIImage imageWithCGImage:snapshot.CGImage];
 CIFilter *filter=[CIFilter filterWithName:@"CIMotionBlur"]; if(!filter)return;
 CGFloat angle=atan2(-self.motionDelta.y,self.motionDelta.x);
 [filter setValue:input forKey:kCIInputImageKey];
 [filter setValue:@(radius) forKey:kCIInputRadiusKey];
 [filter setValue:@(angle) forKey:kCIInputAngleKey];
 CIImage *output=filter.outputImage; if(!output)return;
 CGRect hostExtent=input.extent; output=[output imageByCroppingToRect:hostExtent];
 CGFloat scale=snapshot.scale?:UIScreen.mainScreen.scale;
 CGRect f=CGRectIntersection(self.sourceFrame,host.bounds); if(CGRectIsEmpty(f))return;
 CGRect crop=CGRectMake(CGRectGetMinX(f)*scale,(CGRectGetHeight(host.bounds)-CGRectGetMaxY(f))*scale,CGRectGetWidth(f)*scale,CGRectGetHeight(f)*scale);
 crop=CGRectIntersection(crop,hostExtent); if(CGRectIsEmpty(crop))return;
 output=[output imageByCroppingToRect:crop];
 static CIContext *context; static dispatch_once_t onceToken;
 dispatch_once(&onceToken,^{context=[CIContext contextWithOptions:@{kCIContextUseSoftwareRenderer:@NO}];});
 CGImageRef cg=[context createCGImage:output fromRect:output.extent]; if(!cg)return;
 UIImage *blurred=[UIImage imageWithCGImage:cg scale:scale orientation:UIImageOrientationUp];
 CGImageRelease(cg); self.blurImageView.image=blurred;
}
- (void)tick:(CADisplayLink *)link {
 CFTimeInterval now=CACurrentMediaTime();
 if(!self.superview||!self.window||NSProcessInfo.processInfo.lowPowerModeEnabled){[self stopAndClear];return;}
 if(now-self.lastMotionTime>(1.0/60.0))self.shownRadius*=0.80;
 if(self.shownRadius<0.75){[self stopAndClear];return;}
 if(now-self.lastRenderTime>=kRenderInterval){[self renderSnapshotWithRadius:self.shownRadius];self.lastRenderTime=now;}
 double intensity=MMBPrefs.shared.intensity;
 self.alpha=MIN(0.38,0.08+0.30*intensity)*MIN(1.0,self.shownRadius/8.0); self.hidden=NO;
}
+ (MMBVeil *)veilInHost:(UIView *)host {
 MMBVeil *v=objc_getAssociatedObject(host,&kVeilKey);
 if(!v){v=[[MMBVeil alloc]initWithFrame:host.bounds];v.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;objc_setAssociatedObject(host,&kVeilKey,v,OBJC_ASSOCIATION_RETAIN_NONATOMIC);}
 if(v.superview!=host)[host addSubview:v]; [host bringSubviewToFront:v]; return v;
}
+ (void)updateInHost:(UIView *)host frame:(CGRect)frame delta:(CGPoint)delta {
 if(!NSThread.isMainThread){__weak UIView *weakHost=host;dispatch_async(dispatch_get_main_queue(),^{UIView *strongHost=weakHost;if(strongHost)[self updateInHost:strongHost frame:frame delta:delta];});return;}
 MMBPrefs *prefs=MMBPrefs.shared;
 if(!prefs.enabled||prefs.intensity<=0.01||!host||!host.window||NSProcessInfo.processInfo.lowPowerModeEnabled){[self hideInHost:host];return;}
 CGFloat distance=hypot(delta.x,delta.y);if(distance<0.5)return;
 CGFloat gain=0.10+0.50*prefs.intensity;
 CGFloat radius=MIN(kMaxRadius,distance*gain*(0.5+prefs.sensitivity));if(radius<0.75)return;
 MMBVeil *veil=[self veilInHost:host];CGRect clipped=CGRectIntersection(frame,host.bounds);
 if(CGRectIsEmpty(clipped))clipped=host.bounds;
 veil.frame=clipped;veil.sourceFrame=clipped;veil.motionDelta=delta;
 veil.shownRadius=MAX(radius,veil.shownRadius*0.92);veil.lastMotionTime=CACurrentMediaTime();
 veil.hidden=NO;[veil startLink];
}
+ (void)pulseInWindow:(UIWindow *)window direction:(CGPoint)direction {
 if(!NSThread.isMainThread){__weak UIWindow *weakWindow=window;dispatch_async(dispatch_get_main_queue(),^{[self pulseInWindow:weakWindow direction:direction];});return;}
 if(!window){for(UIScene *scene in UIApplication.sharedApplication.connectedScenes){
  if(![scene isKindOfClass:UIWindowScene.class]||scene.activationState!=UISceneActivationStateForegroundActive)continue;
  for(UIWindow *candidate in ((UIWindowScene *)scene).windows)if(candidate.isKeyWindow){window=candidate;break;}
  if(window)break;
 }}
 if(!window)return;
 [self updateInHost:window frame:window.bounds delta:CGPointMake(direction.x*60.0,direction.y*60.0)];
}
+ (void)hideInHost:(UIView *)host {
 if(!host)return;
 if(!NSThread.isMainThread){__weak UIView *weakHost=host;dispatch_async(dispatch_get_main_queue(),^{UIView *strongHost=weakHost;if(strongHost)[self hideInHost:strongHost];});return;}
 MMBVeil *veil=objc_getAssociatedObject(host,&kVeilKey);[veil stopAndClear];
}
@end
