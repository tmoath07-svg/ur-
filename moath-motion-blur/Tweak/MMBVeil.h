#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
@interface MMBVeil : UIView
+ (void)updateInHost:(UIView *)host frame:(CGRect)frame delta:(CGPoint)delta;
+ (void)pulseInWindow:(nullable UIWindow *)window direction:(CGPoint)direction;
+ (void)hideInHost:(UIView *)host;
@end
NS_ASSUME_NONNULL_END
