//
//  KKUserInfoCell.m
//  KOKOFriends
//

#import "KKUserInfoCell.h"

#import "KKUser.h"

@interface KKUserInfoCell ()

@property (nonatomic, strong) UIImageView *avatarImageView;
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UILabel *kokoIDLabel;

@end

@implementation KKUserInfoCell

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
    self.backgroundColor = UIColor.systemBackgroundColor;

    self.avatarImageView = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:@"person.crop.circle.fill"]];
    self.avatarImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.avatarImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.avatarImageView.tintColor = UIColor.systemGray3Color;

    self.nameLabel = [[UILabel alloc] init];
    self.nameLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.nameLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    self.nameLabel.adjustsFontForContentSizeCategory = YES;
    self.nameLabel.textColor = UIColor.labelColor;

    self.kokoIDLabel = [[UILabel alloc] init];
    self.kokoIDLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.kokoIDLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    self.kokoIDLabel.adjustsFontForContentSizeCategory = YES;
    self.kokoIDLabel.textColor = UIColor.secondaryLabelColor;

    [self.contentView addSubview:self.avatarImageView];
    [self.contentView addSubview:self.nameLabel];
    [self.contentView addSubview:self.kokoIDLabel];

    [NSLayoutConstraint activateConstraints:@[
        [self.avatarImageView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-20.0],
        [self.avatarImageView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:16.0],
        [self.avatarImageView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-16.0],
        [self.avatarImageView.widthAnchor constraintEqualToConstant:64.0],
        [self.avatarImageView.heightAnchor constraintEqualToConstant:64.0],

        [self.nameLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:20.0],
        [self.nameLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.avatarImageView.leadingAnchor constant:-16.0],
        [self.nameLabel.bottomAnchor constraintEqualToAnchor:self.contentView.centerYAnchor constant:-2.0],

        [self.kokoIDLabel.leadingAnchor constraintEqualToAnchor:self.nameLabel.leadingAnchor],
        [self.kokoIDLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.avatarImageView.leadingAnchor constant:-16.0],
        [self.kokoIDLabel.topAnchor constraintEqualToAnchor:self.contentView.centerYAnchor constant:2.0]
    ]];

}

- (void)prepareForReuse {
    [super prepareForReuse];
    [self configureWithUser:nil];
}

// 顯示使用者姓名與 KOKO ID；資料尚未完成時使用預設文字。
- (void)configureWithUser:(nullable KKUser *)user {
    self.nameLabel.text = user.name ?: @"載入中…";
    self.kokoIDLabel.text = user != nil
        ? [NSString stringWithFormat:@"KOKO ID：%@", user.kokoID]
        : @"KOKO ID：—";
}

@end
