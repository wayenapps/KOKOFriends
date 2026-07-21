//
//  KKUser.m
//  KOKOFriends
//
//  Created by wayen on 2026/7/19.
//

#import "KKUser.h"

@implementation KKUser

#pragma mark - Initializer

- (nullable instancetype)initWithDictionary:
    (NSDictionary<NSString *, id> *)dictionary {

    NSString *name =
        [self.class validStringFromValue:dictionary[@"name"]];

    NSString *kokoID =
        [self.class validStringFromValue:dictionary[@"kokoid"]];

    if (name.length == 0 || kokoID.length == 0) {
        return nil;
    }

    self = [super init];

    if (self) {
        _name = [name copy];
        _kokoID = [kokoID copy];
    }

    return self;
}

#pragma mark - Private Helper Methods

+ (NSString *)validStringFromValue:(id)value {

    if (![value isKindOfClass:NSString.class]) {
        return @"";
    }

    return (NSString *)value;
}

@end
