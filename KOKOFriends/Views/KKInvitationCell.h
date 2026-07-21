//
//  KKInvitationCell.h
//  KOKOFriends
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class KKFriend;

typedef void (^KKInvitationActionHandler)(NSString *friendID);

@interface KKInvitationCell : UITableViewCell

@property (class, nonatomic, copy, readonly) NSString *reuseIdentifier;
@property (nonatomic, copy, nullable) KKInvitationActionHandler acceptHandler;
@property (nonatomic, copy, nullable) KKInvitationActionHandler rejectHandler;

- (void)configureWithFriend:(KKFriend *)friend;

@end

NS_ASSUME_NONNULL_END
