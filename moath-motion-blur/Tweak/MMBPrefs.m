#import "MMBPrefs.h"

// PreferenceLoader writes specifier values through cfprefsd into the
// com.moath.motionblur domain. Reading that same domain with
// CFPreferencesCopyAppValue works from SpringBoard and from injected app
// processes alike, because cfprefsd (not the host app's sandbox container)
// owns the file. NSUserDefaults persistentDomainForName: does not reliably
// see those values outside the Preferences process, so it is not used here.
NSString *const MMBPrefsDomain = @"com.moath.motionblur";
NSString *const MMBPrefsChangedNotification = @"com.moath.motionblur/prefsChanged";

static id MMBPrefValue(NSString *key) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                                          (__bridge CFStringRef)MMBPrefsDomain);
    return CFBridgingRelease(value);
}

@implementation MMBPrefs { BOOL _enabled; double _intensity; double _sensitivity; }
+ (instancetype)shared { static MMBPrefs *s; static dispatch_once_t t; dispatch_once(&t, ^{ s=[MMBPrefs new]; [s reload]; }); return s; }
- (BOOL)enabled { return _enabled; }
- (double)intensity { return _intensity; }
- (double)sensitivity { return _sensitivity; }
- (void)reload {
    // Pick up writes made by the Preferences bundle since the last read.
    CFPreferencesAppSynchronize((__bridge CFStringRef)MMBPrefsDomain);
    id enabled = MMBPrefValue(@"enabled");
    id intensity = MMBPrefValue(@"intensity");
    id sensitivity = MMBPrefValue(@"sensitivity");
    _enabled = [enabled respondsToSelector:@selector(boolValue)] ? [enabled boolValue] : YES;
    _intensity = [intensity respondsToSelector:@selector(doubleValue)]
        ? MIN(1.0, MAX(0.0, [intensity doubleValue])) : 0.5;
    _sensitivity = [sensitivity respondsToSelector:@selector(doubleValue)]
        ? MIN(1.0, MAX(0.0, [sensitivity doubleValue])) : 0.5;
}
@end
