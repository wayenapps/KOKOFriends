//
//  KKFriend.h
//  KOKOFriends
//
//  Created by wayen on 2026/7/19.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 好友狀態。
typedef NS_ENUM(NSInteger, KKFriendStatus) {
    /// 已送出好友邀請
    KKFriendStatusInvitationSent = 0,

    /// 已成為好友
    KKFriendStatusCompleted = 1,

    /// 收到好友邀請
    KKFriendStatusInviting = 2
};

@interface KKFriend : NSObject

@property (nonatomic, copy, readonly) NSString *fid;
@property (nonatomic, copy, readonly) NSString *name;
@property (nonatomic, assign, readonly) KKFriendStatus status;
@property (nonatomic, assign, readonly) BOOL isTop;
@property (nonatomic, strong, readonly) NSDate *updateDate;

- (nullable instancetype)initWithDictionary:(NSDictionary<NSString *, id> *)dictionary;

@end

NS_ASSUME_NONNULL_END
