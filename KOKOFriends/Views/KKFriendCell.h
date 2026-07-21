//
//  KKFriendCell.h
//  KOKOFriends
//
//  Created by wayen on 2026/7/19.
//

#import <UIKit/UIKit.h>

@class KKFriend;

NS_ASSUME_NONNULL_BEGIN

@interface KKFriendCell : UITableViewCell

@property (class, nonatomic, copy, readonly) NSString *reuseIdentifier;

- (void)configureWithFriend:(KKFriend *)friend;

@end

NS_ASSUME_NONNULL_END
