//
//  KKFriend.m
//  KOKOFriends
//
//  Created by wayen on 2026/7/19.
//

#import "KKFriend.h"

@implementation KKFriend

- (nullable instancetype)initWithDictionary:(NSDictionary<NSString *, id> *)dictionary {

    NSString *fid = [self.class validStringFromValue:dictionary[@"fid"]];
    NSString *name = [self.class validStringFromValue:dictionary[@"name"]];
    NSDate *updateDate = [self.class dateFromUpdateDateValue:dictionary[@"updateDate"]];

    if (fid.length == 0 || name.length == 0 || updateDate == nil) {
        return nil;
    }

    self = [super init];
    if (self) {
        _fid = [fid copy];
        _name = [name copy];
        _status = [self.class statusFromValue:dictionary[@"status"]];
        _isTop = [self.class boolFromValue:dictionary[@"isTop"]];
        _updateDate = updateDate;
    }

    return self;
}

#pragma mark - Private Methods

+ (NSString *)validStringFromValue:(id)value {

    if (![value isKindOfClass:NSString.class]) {
        return @"";
    }

    return (NSString *)value;
}

+ (KKFriendStatus)statusFromValue:(id)value {

    if (![value respondsToSelector:@selector(integerValue)]) {
        return KKFriendStatusInvitationSent;
    }

    NSInteger rawStatus = [value integerValue];

    switch (rawStatus) {

        case KKFriendStatusInvitationSent:
            return KKFriendStatusInvitationSent;

        case KKFriendStatusCompleted:
            return KKFriendStatusCompleted;

        case KKFriendStatusInviting:
            return KKFriendStatusInviting;

        default:
            return KKFriendStatusInvitationSent;
    }
}

+ (BOOL)boolFromValue:(id)value {

    if (![value respondsToSelector:@selector(boolValue)]) {
        return NO;
    }

    return [value boolValue];
}

+ (nullable NSDate *)dateFromUpdateDateValue:(id)value {

    if (![value isKindOfClass:NSString.class]) {
        return nil;
    }

    NSString *dateString = (NSString *)value;

    NSArray<NSString *> *dateFormats = @[
        @"yyyyMMdd",
        @"yyyy/MM/dd"
    ];

    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    formatter.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];

    for (NSString *dateFormat in dateFormats) {

        formatter.dateFormat = dateFormat;

        NSDate *date = [formatter dateFromString:dateString];

        if (date != nil) {
            return date;
        }
    }

    return nil;
}

@end
