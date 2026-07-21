//
//  KKInvitationHeaderView.h
//  KOKOFriends
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface KKInvitationHeaderView : UIControl

@property (nonatomic, copy, nullable) dispatch_block_t tapHandler;

- (void)configureWithCount:(NSInteger)count expanded:(BOOL)expanded;

@end

NS_ASSUME_NONNULL_END
