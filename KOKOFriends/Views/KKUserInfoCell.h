//
//  KKUserInfoCell.h
//  KOKOFriends
//

#import <UIKit/UIKit.h>

@class KKUser;

NS_ASSUME_NONNULL_BEGIN

@interface KKUserInfoCell : UITableViewCell

@property (class, nonatomic, copy, readonly) NSString *reuseIdentifier;

- (void)configureWithUser:(nullable KKUser *)user;

@end

NS_ASSUME_NONNULL_END
