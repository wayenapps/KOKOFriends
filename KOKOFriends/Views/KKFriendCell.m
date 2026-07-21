//
//  KKFriendCell.m
//  KOKOFriends
//
//  Created by wayen on 2026/7/19.
//

#import "KKFriendCell.h"

#import "KKFriend.h"

@interface KKFriendCell ()

@property (nonatomic, strong) UIImageView *avatarImageView;

@property (nonatomic, strong) UIImageView *topImageView;

@property (nonatomic, strong) UILabel *nameLabel;

@property (nonatomic, strong) UILabel *pendingLabel;

@property (nonatomic, strong) NSLayoutConstraint *nameLeadingWithTopConstraint;

@property (nonatomic, strong) NSLayoutConstraint *nameLeadingWithoutTopConstraint;

@property (nonatomic, strong) NSLayoutConstraint *nameTrailingWithPendingConstraint;

@property (nonatomic, strong) NSLayoutConstraint *nameTrailingWithoutPendingConstraint;

@end

@implementation KKFriendCell

#pragma mark - Public Properties

+ (NSString *)reuseIdentifier {
    return NSStringFromClass(self);
}

#pragma mark - Initialization

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier {

    self = [super initWithStyle:style
               reuseIdentifier:reuseIdentifier];

    if (self) {
        [self setupUI];
    }

    return self;
}

#pragma mark - Setup

- (void)setupUI {
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.backgroundColor = UIColor.systemBackgroundColor;
    self.contentView.backgroundColor = UIColor.systemBackgroundColor;

    [self setupAvatarImageView];
    [self setupTopImageView];
    [self setupNameLabel];
    [self setupPendingLabel];
    [self addSubviews];
    [self setupConstraints];


    [self updateTopState:NO];
    [self updatePendingState:NO];
}

- (void)setupAvatarImageView {
    self.avatarImageView = [[UIImageView alloc] init];
    self.avatarImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.avatarImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.avatarImageView.clipsToBounds = YES;
    self.avatarImageView.image =
        [UIImage systemImageNamed:@"person.crop.circle.fill"];
    self.avatarImageView.tintColor = UIColor.systemGray4Color;
}

- (void)setupTopImageView {
    self.topImageView = [[UIImageView alloc] init];
    self.topImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.topImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.topImageView.image = [UIImage systemImageNamed:@"star.fill"];
    self.topImageView.tintColor = UIColor.systemOrangeColor;
}

- (void)setupNameLabel {
    self.nameLabel = [[UILabel alloc] init];
    self.nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.nameLabel.textColor = UIColor.labelColor;
    self.nameLabel.font =
        [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    self.nameLabel.adjustsFontForContentSizeCategory = YES;
    self.nameLabel.numberOfLines = 0;
    self.nameLabel.lineBreakMode = NSLineBreakByWordWrapping;

    [self.nameLabel
        setContentCompressionResistancePriority:UILayoutPriorityDefaultLow
                                        forAxis:UILayoutConstraintAxisHorizontal];
}

- (void)setupPendingLabel {
    self.pendingLabel = [[UILabel alloc] init];
    self.pendingLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.pendingLabel.text = @"邀請中";
    self.pendingLabel.textAlignment = NSTextAlignmentCenter;
    self.pendingLabel.textColor = UIColor.secondaryLabelColor;
    self.pendingLabel.font =
        [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
    self.pendingLabel.adjustsFontForContentSizeCategory = YES;
    self.pendingLabel.numberOfLines = 1;

    self.pendingLabel.layer.cornerRadius = 3.0;
    self.pendingLabel.layer.borderWidth = 1.0;
    self.pendingLabel.layer.borderColor = UIColor.systemGray4Color.CGColor;
    self.pendingLabel.clipsToBounds = YES;

    [self.pendingLabel
        setContentCompressionResistancePriority:UILayoutPriorityRequired
                                        forAxis:UILayoutConstraintAxisHorizontal];

    [self.pendingLabel
        setContentHuggingPriority:UILayoutPriorityRequired
                          forAxis:UILayoutConstraintAxisHorizontal];
}

- (void)addSubviews {
    [self.contentView addSubview:self.avatarImageView];
    [self.contentView addSubview:self.topImageView];
    [self.contentView addSubview:self.nameLabel];
    [self.contentView addSubview:self.pendingLabel];
}

- (void)setupConstraints {
    UILayoutGuide *margins = self.contentView.layoutMarginsGuide;

    self.nameLeadingWithTopConstraint =
        [self.nameLabel.leadingAnchor
            constraintEqualToAnchor:self.topImageView.trailingAnchor
                           constant:6.0];

    self.nameLeadingWithoutTopConstraint =
        [self.nameLabel.leadingAnchor
            constraintEqualToAnchor:self.avatarImageView.trailingAnchor
                           constant:12.0];

    self.nameTrailingWithPendingConstraint =
        [self.nameLabel.trailingAnchor
            constraintLessThanOrEqualToAnchor:self.pendingLabel.leadingAnchor
                                     constant:-12.0];

    self.nameTrailingWithoutPendingConstraint =
        [self.nameLabel.trailingAnchor
            constraintEqualToAnchor:margins.trailingAnchor];

    [NSLayoutConstraint activateConstraints:@[
        [self.avatarImageView.leadingAnchor
            constraintEqualToAnchor:margins.leadingAnchor],
        [self.avatarImageView.centerYAnchor
            constraintEqualToAnchor:self.contentView.centerYAnchor],
        [self.avatarImageView.widthAnchor
            constraintEqualToConstant:40.0],
        [self.avatarImageView.heightAnchor
            constraintEqualToConstant:40.0],
        [self.avatarImageView.topAnchor
            constraintGreaterThanOrEqualToAnchor:margins.topAnchor],
        [self.avatarImageView.bottomAnchor
            constraintLessThanOrEqualToAnchor:margins.bottomAnchor],

        [self.topImageView.leadingAnchor
            constraintEqualToAnchor:self.avatarImageView.trailingAnchor
                           constant:8.0],
        [self.topImageView.centerYAnchor
            constraintEqualToAnchor:self.contentView.centerYAnchor],
        [self.topImageView.widthAnchor
            constraintEqualToConstant:14.0],
        [self.topImageView.heightAnchor
            constraintEqualToConstant:14.0],

        [self.nameLabel.topAnchor
            constraintEqualToAnchor:margins.topAnchor],
        [self.nameLabel.bottomAnchor
            constraintEqualToAnchor:margins.bottomAnchor],

        [self.pendingLabel.trailingAnchor
            constraintEqualToAnchor:margins.trailingAnchor],
        [self.pendingLabel.centerYAnchor
            constraintEqualToAnchor:self.contentView.centerYAnchor],
        [self.pendingLabel.widthAnchor
            constraintGreaterThanOrEqualToConstant:60.0],
        [self.pendingLabel.heightAnchor
            constraintGreaterThanOrEqualToConstant:28.0]
    ]];
}

#pragma mark - Configuration

- (void)configureWithFriend:(KKFriend *)friend {
    self.nameLabel.text = friend.name;

    [self updateTopState:friend.isTop];
    [self updatePendingState:(friend.status == KKFriendStatusInvitationSent)];
}

// isTop 為 API 欄位，只控制星號顯示，畫面沒有置頂操作。
- (void)updateTopState:(BOOL)isTop {
    self.topImageView.hidden = !isTop;

    [NSLayoutConstraint deactivateConstraints:@[
        self.nameLeadingWithTopConstraint,
        self.nameLeadingWithoutTopConstraint
    ]];

    NSLayoutConstraint *activeConstraint =
        isTop
            ? self.nameLeadingWithTopConstraint
            : self.nameLeadingWithoutTopConstraint;

    activeConstraint.active = YES;
}

- (void)updatePendingState:(BOOL)isPending {
    self.pendingLabel.hidden = !isPending;

    [NSLayoutConstraint deactivateConstraints:@[
        self.nameTrailingWithPendingConstraint,
        self.nameTrailingWithoutPendingConstraint
    ]];

    NSLayoutConstraint *activeConstraint =
        isPending
            ? self.nameTrailingWithPendingConstraint
            : self.nameTrailingWithoutPendingConstraint;

    activeConstraint.active = YES;
}


#pragma mark - Reuse

// Cell 重複使用前清除上一筆好友留下的狀態。
- (void)prepareForReuse {
    [super prepareForReuse];

    self.nameLabel.text = nil;

    [self updateTopState:NO];
    [self updatePendingState:NO];
}

@end
