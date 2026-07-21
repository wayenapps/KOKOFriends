//
//  KKInvitationHeaderView.m
//  KOKOFriends
//

#import "KKInvitationHeaderView.h"

@interface KKInvitationHeaderView ()

@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIImageView *chevronImageView;

@end

@implementation KKInvitationHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = UIColor.secondarySystemBackgroundColor;
    [self addTarget:self action:@selector(handleTap)
     forControlEvents:UIControlEventTouchUpInside];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    self.titleLabel.adjustsFontForContentSizeCategory = YES;

    self.chevronImageView = [[UIImageView alloc] init];
    self.chevronImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.chevronImageView.tintColor = UIColor.secondaryLabelColor;
    self.chevronImageView.contentMode = UIViewContentModeScaleAspectFit;

    [self addSubview:self.titleLabel];
    [self addSubview:self.chevronImageView];

    [NSLayoutConstraint activateConstraints:@[
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16.0],
        [self.titleLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.chevronImageView.leadingAnchor constant:-8.0],

        [self.chevronImageView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16.0],
        [self.chevronImageView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.chevronImageView.widthAnchor constraintEqualToConstant:16.0],
        [self.chevronImageView.heightAnchor constraintEqualToConstant:16.0]
    ]];

}

- (void)configureWithCount:(NSInteger)count expanded:(BOOL)expanded {
    self.titleLabel.text = [NSString stringWithFormat:@"好友邀請 %ld", (long)count];
    self.chevronImageView.image = [UIImage systemImageNamed:
        expanded ? @"chevron.down" : @"chevron.right"];
}

- (void)handleTap {
    if (self.tapHandler != nil) {
        self.tapHandler();
    }
}

@end
