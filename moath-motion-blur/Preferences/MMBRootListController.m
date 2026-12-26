#import "MMBRootListController.h"
#import <Preferences/PSSpecifier.h>
@implementation MMBRootListController
- (NSArray *)specifiers {
    if (!_specifiers) _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    return _specifiers;
}
- (void)restoreDefaults {
    NSDictionary *defaults = @{@"enabled": @YES, @"intensity": @0.5, @"sensitivity": @0.5};
    [[NSUserDefaults standardUserDefaults] setPersistentDomain:defaults forName:@"com.moath.motionblur"];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
        CFSTR("com.moath.motionblur/prefsChanged"), NULL, NULL, true);
    [self reloadSpecifiers];
}
@end
