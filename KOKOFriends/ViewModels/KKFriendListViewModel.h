//
//  KKFriendListViewModel.h
//  KOKOFriends
//

#import <Foundation/Foundation.h>

@class KKAPIClient;
@class KKFriend;
@class KKUser;

NS_ASSUME_NONNULL_BEGIN

typedef void (^KKFriendListViewModelCompletion)(NSError * _Nullable error);

/// 好友頁面的 Demo 情境。
typedef NS_ENUM(NSInteger, KKFriendDemoState) {
    /// 無好友
    KKFriendDemoStateEmpty = 0,

    /// 好友列表，不含邀請
    KKFriendDemoStateFriendsWithoutInvitation,

    /// 好友列表，包含邀請
    KKFriendDemoStateFriendsWithInvitation
};

@interface KKFriendListViewModel : NSObject

@property (nonatomic, strong, readonly, nullable) KKUser *user;
@property (nonatomic, copy, readonly) NSArray<KKFriend *> *friends;
@property (nonatomic, copy, readonly) NSArray<KKFriend *> *displayedFriends;
@property (nonatomic, copy, readonly) NSArray<KKFriend *> *invitationFriends;
@property (nonatomic, assign, readonly) KKFriendDemoState demoState;

- (instancetype)initWithAPIClient:(KKAPIClient *)APIClient NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (void)fetchInitialDataWithCompletion:(KKFriendListViewModelCompletion _Nullable)completion;
- (void)addFriendsWithCompletion:(KKFriendListViewModelCompletion _Nullable)completion;
- (void)refreshDemoStateWithCompletion:(KKFriendListViewModelCompletion _Nullable)completion;
- (void)filterFriendsWithKeyword:(NSString *)keyword;

// The provided API has no write endpoint, so invitation actions update local state only.
- (void)acceptInvitationWithFID:(NSString *)fid;
- (void)rejectInvitationWithFID:(NSString *)fid;

@end

NS_ASSUME_NONNULL_END
