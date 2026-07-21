//
//  KKFriendListViewModel.m
//  KOKOFriends
//

#import "KKFriendListViewModel.h"

#import "KKAPIClient.h"
#import "KKFriend.h"
#import "KKUser.h"

@interface KKFriendListViewModel ()

@property (nonatomic, strong) KKAPIClient *APIClient;
@property (nonatomic, strong, nullable) KKUser *user;
@property (nonatomic, copy) NSArray<KKFriend *> *friends;
@property (nonatomic, copy) NSArray<KKFriend *> *displayedFriends;
@property (nonatomic, copy) NSArray<KKFriend *> *invitationFriends;
@property (nonatomic, assign) KKFriendDemoState demoState;
@property (nonatomic, copy) NSString *currentKeyword;

- (NSArray<KKFriend *> *)mergeFriendList:(NSArray<KKFriend *> *)firstList
                              secondList:(NSArray<KKFriend *> *)secondList;
- (void)applyFriendPayload:(NSArray<KKFriend *> *)friends
                     state:(KKFriendDemoState)state;

@end

@implementation KKFriendListViewModel

- (instancetype)initWithAPIClient:(KKAPIClient *)APIClient {
    if (APIClient == nil) {
        return nil;
    }

    self = [super init];
    if (self) {
        _APIClient = APIClient;
        _friends = @[];
        _displayedFriends = @[];
        _invitationFriends = @[];
        _demoState = KKFriendDemoStateEmpty;
        _currentKeyword = @"";
    }
    return self;
}

#pragma mark - Initial State

// 同時取得使用者資料與 friend4，兩個請求都完成後才更新畫面。
- (void)fetchInitialDataWithCompletion:
    (KKFriendListViewModelCompletion _Nullable)completion {

    dispatch_group_t group = dispatch_group_create();
    // 序列 Queue 用來集中寫入多個 API 回傳結果，避免同時修改變數。
    dispatch_queue_t resultQueue = dispatch_queue_create(
        "com.kokofriends.initial-state-result",
        DISPATCH_QUEUE_SERIAL
    );

    __block KKUser *fetchedUser = nil;
    __block NSArray<KKFriend *> *emptyFriends = nil;
    __block NSError *userError = nil;
    __block NSError *friendError = nil;

    dispatch_group_enter(group);
    [self.APIClient fetchUserWithCompletion:^(KKUser * _Nullable user,
                                               NSError * _Nullable error) {
        dispatch_async(resultQueue, ^{
            fetchedUser = user;
            userError = error;
            dispatch_group_leave(group);
        });
    }];

    dispatch_group_enter(group);
    [self.APIClient fetchFriendList4WithCompletion:
        ^(NSArray<KKFriend *> * _Nullable friends,
          NSError * _Nullable error) {
        dispatch_async(resultQueue, ^{
            emptyFriends = friends;
            friendError = error;
            dispatch_group_leave(group);
        });
    }];

    __weak typeof(self) weakSelf = self;
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (strongSelf == nil) {
            return;
        }

        if (userError != nil) {
            if (completion != nil) {
                completion(userError);
            }
            return;
        }

        if (friendError != nil) {
            if (completion != nil) {
                completion(friendError);
            }
            return;
        }

        strongSelf.user = fetchedUser;
        [strongSelf applyFriendPayload:emptyFriends ?: @[]
                                 state:KKFriendDemoStateEmpty];

        if (completion != nil) {
            completion(nil);
        }
    });
}

#pragma mark - Add Friends

// 取得 friend1、friend2，依 fid 去重後組成好友列表。
- (void)addFriendsWithCompletion:
    (KKFriendListViewModelCompletion _Nullable)completion {

    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t resultQueue = dispatch_queue_create(
        "com.kokofriends.merge-friends-result",
        DISPATCH_QUEUE_SERIAL
    );

    __block NSArray<KKFriend *> *friendList1 = nil;
    __block NSArray<KKFriend *> *friendList2 = nil;
    __block NSError *friendList1Error = nil;
    __block NSError *friendList2Error = nil;

    dispatch_group_enter(group);
    [self.APIClient fetchFriendList1WithCompletion:
        ^(NSArray<KKFriend *> * _Nullable friends,
          NSError * _Nullable error) {
        dispatch_async(resultQueue, ^{
            friendList1 = friends;
            friendList1Error = error;
            dispatch_group_leave(group);
        });
    }];

    dispatch_group_enter(group);
    [self.APIClient fetchFriendList2WithCompletion:
        ^(NSArray<KKFriend *> * _Nullable friends,
          NSError * _Nullable error) {
        dispatch_async(resultQueue, ^{
            friendList2 = friends;
            friendList2Error = error;
            dispatch_group_leave(group);
        });
    }];

    __weak typeof(self) weakSelf = self;
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (strongSelf == nil) {
            return;
        }

        if (friendList1Error != nil) {
            if (completion != nil) {
                completion(friendList1Error);
            }
            return;
        }

        if (friendList2Error != nil) {
            if (completion != nil) {
                completion(friendList2Error);
            }
            return;
        }

        NSArray<KKFriend *> *merged =
            [strongSelf mergeFriendList:friendList1 ?: @[]
                             secondList:friendList2 ?: @[]];

        [strongSelf applyFriendPayload:merged
                                 state:KKFriendDemoStateFriendsWithoutInvitation];

        if (completion != nil) {
            completion(nil);
        }
    });
}

#pragma mark - Pull To Refresh Demo Cycle

// 展示流程：一般好友列表 → 含邀請列表 → 空好友列表。
- (void)refreshDemoStateWithCompletion:
    (KKFriendListViewModelCompletion _Nullable)completion {

    if (self.demoState == KKFriendDemoStateFriendsWithoutInvitation) {
        __weak typeof(self) weakSelf = self;
        [self.APIClient fetchFriendList3WithCompletion:
            ^(NSArray<KKFriend *> * _Nullable friends,
              NSError * _Nullable error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                __strong typeof(weakSelf) strongSelf = weakSelf;
                if (strongSelf == nil) {
                    return;
                }

                if (error != nil) {
                    if (completion != nil) {
                        completion(error);
                    }
                    return;
                }

                [strongSelf applyFriendPayload:friends ?: @[]
                                         state:KKFriendDemoStateFriendsWithInvitation];

                if (completion != nil) {
                    completion(nil);
                }
            });
        }];
        return;
    }

    __weak typeof(self) weakSelf = self;
    [self.APIClient fetchFriendList4WithCompletion:
        ^(NSArray<KKFriend *> * _Nullable friends,
          NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (strongSelf == nil) {
                return;
            }

            if (error != nil) {
                if (completion != nil) {
                    completion(error);
                }
                return;
            }

            [strongSelf applyFriendPayload:friends ?: @[]
                                     state:KKFriendDemoStateEmpty];

            if (completion != nil) {
                completion(nil);
            }
        });
    }];
}

#pragma mark - Search

// 搜尋只改變 displayedFriends，不覆蓋原始 friends。
- (void)filterFriendsWithKeyword:(NSString *)keyword {
    self.currentKeyword =
        [keyword stringByTrimmingCharactersInSet:
            NSCharacterSet.whitespaceAndNewlineCharacterSet];

    if (self.currentKeyword.length == 0) {
        self.displayedFriends = self.friends;
        return;
    }

    NSPredicate *predicate = [NSPredicate predicateWithBlock:
        ^BOOL(KKFriend *friend, NSDictionary<NSString *, id> *bindings) {
        return [friend.name localizedCaseInsensitiveContainsString:self.currentKeyword];
    }];

    self.displayedFriends =
        [self.friends filteredArrayUsingPredicate:predicate];
}

#pragma mark - Invitation Actions

// 接受邀請：從邀請名單移除，並加入一般好友列表。
- (void)acceptInvitationWithFID:(NSString *)fid {
    KKFriend *acceptedFriend = nil;
    NSMutableArray<KKFriend *> *remainingInvitations =
        [self.invitationFriends mutableCopy];

    for (KKFriend *friend in self.invitationFriends) {
        if ([friend.fid isEqualToString:fid]) {
            acceptedFriend = friend;
            [remainingInvitations removeObject:friend];
            break;
        }
    }

    if (acceptedFriend == nil) {
        return;
    }

    self.invitationFriends = [remainingInvitations copy];
    self.friends = [self.friends arrayByAddingObject:acceptedFriend];
    [self filterFriendsWithKeyword:self.currentKeyword ?: @""];
}

// 拒絕邀請：只從邀請名單移除。
- (void)rejectInvitationWithFID:(NSString *)fid {
    NSPredicate *predicate = [NSPredicate predicateWithBlock:
        ^BOOL(KKFriend *friend, NSDictionary<NSString *, id> *bindings) {
        return ![friend.fid isEqualToString:fid];
    }];

    self.invitationFriends =
        [self.invitationFriends filteredArrayUsingPredicate:predicate];
}

#pragma mark - State Mapping

- (void)applyFriendPayload:(NSArray<KKFriend *> *)friends
                     state:(KKFriendDemoState)state {

    self.demoState = state;

    NSPredicate *invitationPredicate = [NSPredicate predicateWithBlock:
        ^BOOL(KKFriend *friend, NSDictionary<NSString *, id> *bindings) {
        return friend.status == KKFriendStatusInviting;
    }];

    NSArray<KKFriend *> *invitationFriends =
        [friends filteredArrayUsingPredicate:invitationPredicate];

    // 只有畫面 1-(3) 顯示好友邀請；畫面 1-(2) 即使 API 內含 status = 2 也不顯示。
    self.invitationFriends =
        state == KKFriendDemoStateFriendsWithInvitation
            ? invitationFriends
            : @[];

    NSPredicate *friendPredicate = [NSPredicate predicateWithBlock:
        ^BOOL(KKFriend *friend, NSDictionary<NSString *, id> *bindings) {
        return friend.status != KKFriendStatusInviting;
    }];

    self.friends =
        state == KKFriendDemoStateEmpty
            ? @[]
            : [friends filteredArrayUsingPredicate:friendPredicate];

    [self filterFriendsWithKeyword:self.currentKeyword ?: @""];
}

#pragma mark - Merge

- (NSArray<KKFriend *> *)mergeFriendList:(NSArray<KKFriend *> *)firstList
                              secondList:(NSArray<KKFriend *> *)secondList {

    NSMutableDictionary<NSString *, KKFriend *> *friendByFID =
        [NSMutableDictionary dictionary];
    NSMutableArray<NSString *> *orderedFIDs = [NSMutableArray array];

    NSArray<KKFriend *> *allFriends =
        [firstList arrayByAddingObjectsFromArray:secondList];

    for (KKFriend *friend in allFriends) {
        KKFriend *existingFriend = friendByFID[friend.fid];

        if (existingFriend == nil) {
            friendByFID[friend.fid] = friend;
            [orderedFIDs addObject:friend.fid];
            continue;
        }

        if ([friend.updateDate compare:existingFriend.updateDate]
            == NSOrderedDescending) {
            friendByFID[friend.fid] = friend;
        }
    }

    NSMutableArray<KKFriend *> *mergedFriends =
        [NSMutableArray arrayWithCapacity:orderedFIDs.count];

    for (NSString *fid in orderedFIDs) {
        KKFriend *friend = friendByFID[fid];
        if (friend != nil) {
            [mergedFriends addObject:friend];
        }
    }

    return [mergedFriends copy];
}

@end
