#import "MMBRootListController.h"
#import <Preferences/PSSpecifier.h>
@implementation MMBRootListController
- (NSArray *)specifiers {
    if (!_specifiers) _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    return _specifiers;
}
- (void)restoreDefaults {
    // Write through cfprefsd into the same domain the specifiers use, so the
    // tweak (which reads with CFPreferencesCopyAppValue) sees the reset.
    // setPersistentDomain:forName: writes to a different store and would
    // leave the tweak reading stale values.
    NSDictionary *defaults = @{@"enabled": @YES, @"intensity": @0.5, @"sensitivity": @0.5};
    for (NSString *key in defaults) {
        CFPreferencesSetAppValue((__bridge CFStringRef)key,
                                 (__bridge CFPropertyListRef)defaults[key],
                                 CFSTR("com.moath.motionblur"));
    }
    CFPreferencesAppSynchronize(CFSTR("com.moath.motionblur"));
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
        CFSTR("com.moath.motionblur/prefsChanged"), NULL, NULL, true);
    [self reloadSpecifiers];
}
@end
