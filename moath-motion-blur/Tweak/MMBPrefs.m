#import "MMBPrefs.h"
NSString *const MMBPrefsDomain = @"com.moath.motionblur";
NSString *const MMBPrefsChangedNotification = @"com.moath.motionblur/prefsChanged";
@implementation MMBPrefs { BOOL _enabled; double _intensity; double _sensitivity; }
+ (instancetype)shared { static MMBPrefs *s; static dispatch_once_t t; dispatch_once(&t, ^{ s=[MMBPrefs new]; [s reload]; }); return s; }
- (BOOL)enabled { return _enabled; }
- (double)intensity { return _intensity; }
- (double)sensitivity { return _sensitivity; }
- (void)reload {
 NSDictionary *d=[[NSUserDefaults standardUserDefaults] persistentDomainForName:MMBPrefsDomain];
 _enabled=d[@"enabled"] ? [d[@"enabled"] boolValue] : YES;
 _intensity=d[@"intensity"] ? MIN(1.0,MAX(0.0,[d[@"intensity"] doubleValue])) : 0.5;
 _sensitivity=d[@"sensitivity"] ? MIN(1.0,MAX(0.0,[d[@"sensitivity"] doubleValue])) : 0.5;
}
@end
