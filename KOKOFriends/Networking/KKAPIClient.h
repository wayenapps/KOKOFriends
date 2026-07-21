//
//  KKAPIClient.h
//  KOKOFriends
//

#import <Foundation/Foundation.h>

@class KKUser;
@class KKFriend;

NS_ASSUME_NONNULL_BEGIN

/// API 請求錯誤代碼。
typedef NS_ENUM(NSInteger, KKAPIClientErrorCode) {
    /// URL 格式錯誤
    KKAPIClientErrorInvalidURL = 1000,

    /// 回應格式不正確
    KKAPIClientErrorInvalidResponse,

    /// HTTP 狀態碼錯誤
    KKAPIClientErrorHTTPStatus,

    /// 回傳資料為空
    KKAPIClientErrorEmptyData,

    /// JSON 格式不正確
    KKAPIClientErrorInvalidJSON
};

typedef void (^KKUserCompletion)(KKUser * _Nullable user,
                                  NSError * _Nullable error);

typedef void (^KKFriendListCompletion)(NSArray<KKFriend *> * _Nullable friends,
                                        NSError * _Nullable error);

@interface KKAPIClient : NSObject

- (void)fetchUserWithCompletion:(KKUserCompletion _Nullable)completion;
- (void)fetchFriendList1WithCompletion:(KKFriendListCompletion _Nullable)completion;
- (void)fetchFriendList2WithCompletion:(KKFriendListCompletion _Nullable)completion;
- (void)fetchFriendList3WithCompletion:(KKFriendListCompletion _Nullable)completion;
- (void)fetchFriendList4WithCompletion:(KKFriendListCompletion _Nullable)completion;

@end

NS_ASSUME_NONNULL_END
