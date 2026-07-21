//
//  KKEmptyStateCell.h
//  KOKOFriends
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface KKEmptyStateCell : UITableViewCell

@property (class, nonatomic, copy, readonly) NSString *reuseIdentifier;
@property (nonatomic, copy, nullable) dispatch_block_t addFriendHandler;

@end

NS_ASSUME_NONNULL_END
