//
//  KKLoadingView.m
//  KOKOFriends
//

#import "KKLoadingView.h"

@interface KKLoadingView ()

@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;

@end

@implementation KKLoadingView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.backgroundColor = UIColor.systemBackgroundColor;
    self.hidden = YES;

    UIImageView *imageView = [[UIImageView alloc] initWithImage:
        [UIImage imageNamed:@"friends_empty"]];
    imageView.translatesAutoresizingMaskIntoConstraints = NO;
    imageView.contentMode = UIViewContentModeScaleAspectFit;

    self.activityIndicator = [[UIActivityIndicatorView alloc]
        initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    self.activityIndicator.translatesAutoresizingMaskIntoConstraints = NO;
    self.activityIndicator.hidesWhenStopped = YES;

    UILabel *label = [[UILabel alloc] init];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    label.textColor = UIColor.secondaryLabelColor;
    label.textAlignment = NSTextAlignmentCenter;
    label.text = @"載入好友資料中…";

    [self addSubview:imageView];
    [self addSubview:self.activityIndicator];
    [self addSubview:label];

    [NSLayoutConstraint activateConstraints:@[
        [imageView.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [imageView.centerYAnchor constraintEqualToAnchor:self.topAnchor
                                                constant:CGRectGetHeight(UIScreen.mainScreen.bounds) / 3.0],
        [imageView.widthAnchor constraintEqualToConstant:220.0],
        [imageView.heightAnchor constraintEqualToConstant:176.0],

        [self.activityIndicator.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.activityIndicator.topAnchor constraintEqualToAnchor:imageView.bottomAnchor constant:24.0],

        [label.topAnchor constraintEqualToAnchor:self.activityIndicator.bottomAnchor constant:12.0],
        [label.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:24.0],
        [label.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-24.0]
    ]];
}

// 顯示遮罩並開始轉動進度指示器。
- (void)startLoading {
    self.hidden = NO;
    [self.activityIndicator startAnimating];
}

// 停止動畫並隱藏 Loading。
- (void)stopLoading {
    [self.activityIndicator stopAnimating];
    self.hidden = YES;
}

@end
