//
//  KKAPIClient.m
//  KOKOFriends
//
//  Created by wayen on 2026/7/19.
//

#import "KKAPIClient.h"

#import "KKUser.h"
#import "KKFriend.h"

static NSString * const KKAPIClientErrorDomain =
    @"com.wayen.KOKOFriends.KKAPIClient";

#pragma mark - API Configuration

static NSString * const KKAPIBaseURLString =
    @"https://dimanyen.github.io";

static NSString * const KKAPIUserPath = @"man.json";
static NSString * const KKAPIFriendList1Path = @"friend1.json";
static NSString * const KKAPIFriendList2Path = @"friend2.json";
static NSString * const KKAPIFriendList3Path = @"friend3.json";
static NSString * const KKAPIFriendList4Path = @"friend4.json";

@interface KKAPIClient ()

- (NSString *)URLStringWithPath:(NSString *)path;

- (void)fetchUserWithURLString:(NSString *)URLString
                    completion:(KKUserCompletion)completion;

- (void)fetchFriendListWithURLString:(NSString *)URLString
                          completion:(KKFriendListCompletion)completion;

- (void)performGETWithURLString:(NSString *)URLString
                    completion:(void (^)(id _Nullable JSONObject,
                                         NSError * _Nullable error))completion;

- (NSError *)errorWithCode:(KKAPIClientErrorCode)code
               description:(NSString *)description;

@end

@implementation KKAPIClient

#pragma mark - Public Methods

///API - 使⽤者資料
- (void)fetchUserWithCompletion:(KKUserCompletion _Nullable)completion {
    if (completion == nil) {
        return;
    }

    NSString *URLString = [self URLStringWithPath:KKAPIUserPath];

    [self fetchUserWithURLString:URLString
                      completion:completion];
}

///API - 好友列表1
- (void)fetchFriendList1WithCompletion:
    (KKFriendListCompletion _Nullable)completion {

    if (completion == nil) {
        return;
    }

    NSString *URLString =
        [self URLStringWithPath:KKAPIFriendList1Path];

    [self fetchFriendListWithURLString:URLString
                            completion:completion];
}

///API - 好友列表2
- (void)fetchFriendList2WithCompletion:
    (KKFriendListCompletion _Nullable)completion {

    if (completion == nil) {
        return;
    }

    NSString *URLString =
        [self URLStringWithPath:KKAPIFriendList2Path];

    [self fetchFriendListWithURLString:URLString
                            completion:completion];
}

///API - 好友列表含邀請列表
- (void)fetchFriendList3WithCompletion:
    (KKFriendListCompletion _Nullable)completion {

    if (completion == nil) {
        return;
    }

    NSString *URLString =
        [self URLStringWithPath:KKAPIFriendList3Path];

    [self fetchFriendListWithURLString:URLString
                            completion:completion];
}

///API - 無資料邀請/好友列表
- (void)fetchFriendList4WithCompletion:
    (KKFriendListCompletion _Nullable)completion {

    if (completion == nil) {
        return;
    }

    NSString *URLString =
        [self URLStringWithPath:KKAPIFriendList4Path];

    [self fetchFriendListWithURLString:URLString
                            completion:completion];
}

#pragma mark - URL Configuration

- (NSString *)URLStringWithPath:(NSString *)path {
    return [NSString stringWithFormat:@"%@/%@",
                                      KKAPIBaseURLString,
                                      path];
}

#pragma mark - Private Networking Methods

- (void)fetchUserWithURLString:(NSString *)URLString
                    completion:(KKUserCompletion)completion {

    [self performGETWithURLString:URLString
                      completion:^(id _Nullable JSONObject,
                                   NSError * _Nullable error) {

        if (error != nil) {
            completion(nil, error);
            return;
        }

        if (![JSONObject isKindOfClass:NSDictionary.class]) {
            NSError *invalidJSONError =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"使用者 API 最外層 JSON 格式不正確。"];

            completion(nil, invalidJSONError);
            return;
        }

        NSDictionary<NSString *, id> *rootDictionary =
            (NSDictionary<NSString *, id> *)JSONObject;

        id responseValue = rootDictionary[@"response"];

        if (![responseValue isKindOfClass:NSArray.class]) {
            NSError *invalidJSONError =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"使用者 API 缺少有效的 response 陣列。"];

            completion(nil, invalidJSONError);
            return;
        }

        NSArray *responseArray = (NSArray *)responseValue;

        if (responseArray.count == 0) {
            NSError *invalidJSONError =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"使用者 API 沒有任何資料。"];

            completion(nil, invalidJSONError);
            return;
        }

        id userValue = responseArray.firstObject;

        if (![userValue isKindOfClass:NSDictionary.class]) {
            NSError *invalidJSONError =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"使用者資料項目格式不正確。"];

            completion(nil, invalidJSONError);
            return;
        }

        NSDictionary<NSString *, id> *userDictionary =
            (NSDictionary<NSString *, id> *)userValue;

        KKUser *user =
            [[KKUser alloc] initWithDictionary:userDictionary];

        if (user == nil) {
            NSError *invalidJSONError =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"使用者資料缺少必要欄位。"];

            completion(nil, invalidJSONError);
            return;
        }

        completion(user, nil);
    }];
}

- (void)fetchFriendListWithURLString:(NSString *)URLString
                          completion:(KKFriendListCompletion)completion {

    [self performGETWithURLString:URLString
                      completion:^(id _Nullable JSONObject,
                                   NSError * _Nullable error) {

        if (error != nil) {
            completion(nil, error);
            return;
        }

        if (![JSONObject isKindOfClass:NSDictionary.class]) {
            NSError *invalidJSONError =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"好友 API 最外層 JSON 格式不正確。"];

            completion(nil, invalidJSONError);
            return;
        }

        NSDictionary<NSString *, id> *rootDictionary =
            (NSDictionary<NSString *, id> *)JSONObject;

        id responseValue = rootDictionary[@"response"];

        if (![responseValue isKindOfClass:NSArray.class]) {
            NSError *invalidJSONError =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"好友 API 缺少有效的 response 陣列。"];

            completion(nil, invalidJSONError);
            return;
        }

        NSArray *responseArray = (NSArray *)responseValue;

        NSMutableArray<KKFriend *> *friends =
            [NSMutableArray arrayWithCapacity:responseArray.count];

        for (id friendValue in responseArray) {

            if (![friendValue isKindOfClass:NSDictionary.class]) {
                NSError *invalidJSONError =
                    [self errorWithCode:KKAPIClientErrorInvalidJSON
                            description:@"好友資料項目格式不正確。"];

                completion(nil, invalidJSONError);
                return;
            }

            NSDictionary<NSString *, id> *friendDictionary =
                (NSDictionary<NSString *, id> *)friendValue;

            KKFriend *friend =
                [[KKFriend alloc] initWithDictionary:friendDictionary];

            if (friend == nil) {
                NSError *invalidJSONError =
                    [self errorWithCode:KKAPIClientErrorInvalidJSON
                            description:@"好友資料缺少必要欄位。"];

                completion(nil, invalidJSONError);
                return;
            }

            [friends addObject:friend];
        }

        completion([friends copy], nil);
    }];
}

// 共用 GET 請求：檢查 URL、HTTP 狀態與 JSON 格式，再回傳解析結果。
- (void)performGETWithURLString:(NSString *)URLString
                    completion:(void (^)(id _Nullable JSONObject,
                                         NSError * _Nullable error))completion {

    NSURL *URL = [NSURL URLWithString:URLString];

    if (URL == nil) {
        NSError *error =
            [self errorWithCode:KKAPIClientErrorInvalidURL
                    description:@"無法建立有效的 API URL。"];

        completion(nil, error);
        return;
    }

    NSURLSessionDataTask *task =
        [NSURLSession.sharedSession
         dataTaskWithURL:URL
         completionHandler:^(NSData * _Nullable data,
                             NSURLResponse * _Nullable response,
                             NSError * _Nullable networkError) {

        if (networkError != nil) {
            completion(nil, networkError);
            return;
        }

        if (![response isKindOfClass:NSHTTPURLResponse.class]) {
            NSError *error =
                [self errorWithCode:KKAPIClientErrorInvalidResponse
                        description:@"伺服器回應格式不正確。"];

            completion(nil, error);
            return;
        }

        NSHTTPURLResponse *HTTPResponse =
            (NSHTTPURLResponse *)response;

        if (HTTPResponse.statusCode < 200 ||
            HTTPResponse.statusCode >= 300) {

            NSString *description =
                [NSString stringWithFormat:
                    @"HTTP 請求失敗，狀態碼：%ld",
                    (long)HTTPResponse.statusCode];

            NSError *error =
                [self errorWithCode:KKAPIClientErrorHTTPStatus
                        description:description];

            completion(nil, error);
            return;
        }

        if (data.length == 0) {
            NSError *error =
                [self errorWithCode:KKAPIClientErrorEmptyData
                        description:@"伺服器回傳空資料。"];

            completion(nil, error);
            return;
        }

        NSError *JSONError = nil;

        id JSONObject =
            [NSJSONSerialization JSONObjectWithData:data
                                            options:0
                                              error:&JSONError];

        if (JSONError != nil || JSONObject == nil) {
            NSError *error =
                [self errorWithCode:KKAPIClientErrorInvalidJSON
                        description:@"JSON 解析失敗。"];

            completion(nil, error);
            return;
        }

        completion(JSONObject, nil);
    }];

    [task resume];
}

#pragma mark - Private Error Methods

- (NSError *)errorWithCode:(KKAPIClientErrorCode)code
               description:(NSString *)description {

    NSDictionary<NSString *, id> *userInfo = @{
        NSLocalizedDescriptionKey : description
    };

    return [NSError errorWithDomain:KKAPIClientErrorDomain
                               code:code
                           userInfo:userInfo];
}

@end
