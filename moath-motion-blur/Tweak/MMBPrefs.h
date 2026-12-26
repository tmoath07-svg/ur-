#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
extern NSString *const MMBPrefsDomain;
extern NSString *const MMBPrefsChangedNotification;
@interface MMBPrefs : NSObject
@property (class, readonly) MMBPrefs *shared;
@property (nonatomic, readonly) BOOL enabled;
@property (nonatomic, readonly) double intensity;
@property (nonatomic, readonly) double sensitivity;
- (void)reload;
@end
NS_ASSUME_NONNULL_END
