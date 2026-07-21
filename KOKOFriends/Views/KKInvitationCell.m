//
//  KKInvitationCell.m
//  KOKOFriends
//

#import "KKInvitationCell.h"

#import "KKFriend.h"

static const CGFloat kInvitationButtonSize = 30.0f;
static const CGFloat kInvitationButtonSpacing = 10.0f;
static const CGFloat kInvitationIconSize = 15.0f;

@interface KKInvitationCell ()

@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UIImageView *avatarImageView;
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UIButton *acceptButton;
@property (nonatomic, strong) UIButton *rejectButton;
@property (nonatomic, copy) NSString *friendID;

@end

@implementation KKInvitationCell

+ (NSString *)reuseIdentifier {
    return NSStringFromClass(self);
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style
              reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.backgroundColor = UIColor.secondarySystemBackgroundColor;

    self.cardView = [[UIView alloc] init];
    self.cardView.translatesAutoresizingMaskIntoConstraints = NO;
    self.cardView.backgroundColor = UIColor.systemBackgroundColor;
    self.cardView.layer.cornerRadius = 8.0;

    self.avatarImageView = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:@"person.crop.circle.fill"]];
    self.avatarImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.avatarImageView.tintColor = UIColor.systemGray3Color;
    self.avatarImageView.contentMode = UIViewContentModeScaleAspectFit;

    self.nameLabel = [[UILabel alloc] init];
    self.nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.nameLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    self.nameLabel.adjustsFontForContentSizeCategory = YES;

    // 接受與拒絕按鈕只負責回傳目前邀請的 fid。
    self.acceptButton = [self actionButtonWithImageName:@"checkmark"
                                              tintColor:UIColor.systemGreenColor
                                                 action:@selector(handleAcceptTap)];
    self.rejectButton = [self actionButtonWithImageName:@"xmark"
                                              tintColor:UIColor.systemPinkColor
                                                 action:@selector(handleRejectTap)];

    [self.contentView addSubview:self.cardView];
    [self.cardView addSubview:self.avatarImageView];
    [self.cardView addSubview:self.nameLabel];
    [self.cardView addSubview:self.acceptButton];
    [self.cardView addSubview:self.rejectButton];

    [NSLayoutConstraint activateConstraints:@[
        [self.cardView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:4.0],
        [self.cardView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16.0],
        [self.cardView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16.0],
        [self.cardView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-4.0],
        [self.cardView.heightAnchor constraintGreaterThanOrEqualToConstant:56.0],

        [self.avatarImageView.leadingAnchor constraintEqualToAnchor:self.cardView.leadingAnchor constant:12.0],
        [self.avatarImageView.centerYAnchor constraintEqualToAnchor:self.cardView.centerYAnchor],
        [self.avatarImageView.widthAnchor constraintEqualToConstant:40.0],
        [self.avatarImageView.heightAnchor constraintEqualToConstant:40.0],

        [self.nameLabel.leadingAnchor constraintEqualToAnchor:self.avatarImageView.trailingAnchor constant:12.0],
        [self.nameLabel.centerYAnchor constraintEqualToAnchor:self.cardView.centerYAnchor],
        [self.nameLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.acceptButton.leadingAnchor constant:-8.0],

        [self.acceptButton.centerYAnchor constraintEqualToAnchor:self.cardView.centerYAnchor],
        [self.acceptButton.trailingAnchor constraintEqualToAnchor:self.rejectButton.leadingAnchor constant:-kInvitationButtonSpacing],
        [self.acceptButton.widthAnchor constraintEqualToConstant:kInvitationButtonSize],
        [self.acceptButton.heightAnchor constraintEqualToConstant:kInvitationButtonSize],

        [self.rejectButton.centerYAnchor constraintEqualToAnchor:self.cardView.centerYAnchor],
        [self.rejectButton.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-12.0],
        [self.rejectButton.widthAnchor constraintEqualToConstant:kInvitationButtonSize],
        [self.rejectButton.heightAnchor constraintEqualToConstant:kInvitationButtonSize]
    ]];
}

- (UIButton *)actionButtonWithImageName:(NSString *)imageName
                               tintColor:(UIColor *)tintColor
                                  action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button setImage:[UIImage systemImageNamed:imageName] forState:UIControlStateNormal];
    button.tintColor = tintColor;
    button.layer.borderColor = tintColor.CGColor;
    button.layer.borderWidth = 1.0;
    button.layer.cornerRadius = kInvitationButtonSize / 2.0;

    UIImageSymbolConfiguration *configuration =
        [UIImageSymbolConfiguration configurationWithPointSize:kInvitationIconSize
                                                        weight:UIImageSymbolWeightMedium];
    [button setPreferredSymbolConfiguration:configuration forImageInState:UIControlStateNormal];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.friendID = @"";
    self.nameLabel.text = nil;
    self.acceptHandler = nil;
    self.rejectHandler = nil;
}

- (void)configureWithFriend:(KKFriend *)friend {
    self.friendID = friend.fid ?: @"";
    self.nameLabel.text = friend.name;
    self.acceptButton.accessibilityLabel =
        [NSString stringWithFormat:@"接受 %@ 的好友邀請", friend.name];
    self.rejectButton.accessibilityLabel =
        [NSString stringWithFormat:@"拒絕 %@ 的好友邀請", friend.name];
}

// 接受邀請按鈕。
- (void)handleAcceptTap {
    if (self.acceptHandler != nil) {
        self.acceptHandler(self.friendID);
    }
}

// 拒絕邀請按鈕。
- (void)handleRejectTap {
    if (self.rejectHandler != nil) {
        self.rejectHandler(self.friendID);
    }
}

@end
