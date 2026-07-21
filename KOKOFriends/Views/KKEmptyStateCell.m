//
//  KKEmptyStateCell.m
//  KOKOFriends
//

#import "KKEmptyStateCell.h"

@implementation KKEmptyStateCell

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

    UIImageView *imageView = [[UIImageView alloc] initWithImage:
        [UIImage imageNamed:@"friends_empty"]];
    imageView.translatesAutoresizingMaskIntoConstraints = NO;
    imageView.contentMode = UIViewContentModeScaleAspectFit;

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    titleLabel.adjustsFontForContentSizeCategory = YES;
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.text = @"就從加好友開始吧：）";

    UILabel *descriptionLabel = [[UILabel alloc] init];
    descriptionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    descriptionLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    descriptionLabel.adjustsFontForContentSizeCategory = YES;
    descriptionLabel.textColor = UIColor.secondaryLabelColor;
    descriptionLabel.textAlignment = NSTextAlignmentCenter;
    descriptionLabel.numberOfLines = 0;
    descriptionLabel.text = @"和好友一起用 KOKO，轉帳、分帳都更方便。";

    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    [button setTitle:@"新增好友" forState:UIControlStateNormal];
    button.backgroundColor = UIColor.systemGreenColor;
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    button.layer.cornerRadius = 22.0;
    [button addTarget:self action:@selector(handleAddFriendTap)
     forControlEvents:UIControlEventTouchUpInside];

    [self.contentView addSubview:imageView];
    [self.contentView addSubview:titleLabel];
    [self.contentView addSubview:descriptionLabel];
    [self.contentView addSubview:button];

    [NSLayoutConstraint activateConstraints:@[
        [imageView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:56.0],
        [imageView.centerXAnchor constraintEqualToAnchor:self.contentView.centerXAnchor],
        [imageView.widthAnchor constraintEqualToConstant:260.0],
        [imageView.heightAnchor constraintEqualToConstant:208.0],

        [titleLabel.topAnchor constraintEqualToAnchor:imageView.bottomAnchor constant:20.0],
        [titleLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:32.0],
        [titleLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-32.0],

        [descriptionLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:8.0],
        [descriptionLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:32.0],
        [descriptionLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-32.0],

        [button.topAnchor constraintEqualToAnchor:descriptionLabel.bottomAnchor constant:24.0],
        [button.centerXAnchor constraintEqualToAnchor:self.contentView.centerXAnchor],
        [button.widthAnchor constraintEqualToConstant:180.0],
        [button.heightAnchor constraintEqualToConstant:44.0],
        [button.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-56.0]
    ]];
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.addFriendHandler = nil;
}

// 將點擊事件交回 ViewController。
- (void)handleAddFriendTap {
    if (self.addFriendHandler != nil) {
        self.addFriendHandler();
    }
}

@end
