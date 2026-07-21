//
//  KKFriendListViewController.m
//  KOKOFriends
//

#import "KKFriendListViewController.h"

#import "KKAPIClient.h"
#import "KKFriend.h"
#import "KKEmptyStateCell.h"
#import "KKFriendCell.h"
#import "KKInvitationCell.h"
#import "KKInvitationHeaderView.h"
#import "KKLoadingView.h"
#import "KKUserInfoCell.h"
#import "KKFriendListViewModel.h"
#import "KKUser.h"

/// TableView 的 Section 定義。
typedef NS_ENUM(NSInteger, KKFriendListSection) {
    /// 使用者資訊
    KKFriendListSectionUserInfo = 0,

    /// 好友邀請
    KKFriendListSectionInvitation,

    /// 搜尋列
    KKFriendListSectionSearch,

    /// 好友列表
    KKFriendListSectionFriends,

    /// Section 總數
    KKFriendListSectionTotal
};

static NSString * const KKSearchEmptyCellIdentifier = @"KKSearchEmptyCellIdentifier";

@interface KKFriendListViewController ()
<UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) UIRefreshControl *refreshControl;
@property (nonatomic, strong) KKLoadingView *loadingView;
@property (nonatomic, strong) KKFriendListViewModel *viewModel;

// 進入搜尋前保留列表位置，離開搜尋時再還原。
@property (nonatomic, assign) CGPoint contentOffsetBeforeSearching;
@property (nonatomic, assign) UIEdgeInsets contentInsetBeforeSearching;
@property (nonatomic, assign) BOOL hasSavedSearchState;
@property (nonatomic, assign) BOOL isSearching;
@property (nonatomic, assign) BOOL isInvitationSectionExpanded;

@end

@implementation KKFriendListViewController

#pragma mark - Life Cycle

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupUI];
    [self setupViewModel];
    [self fetchInitialData];
}

#pragma mark - Setup

- (void)setupUI {
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    self.navigationItem.title = @"好友";
    self.navigationController.navigationBar.prefersLargeTitles = NO;

    [self setupTableView];
    [self setupLoadingView];
    [self setupKeyboardDismissGesture];
}

- (void)setupTableView {
    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero
                                                  style:UITableViewStylePlain];
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 72.0;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = UIColor.systemBackgroundColor;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];

    if (@available(iOS 15.0, *)) {
        self.tableView.sectionHeaderTopPadding = 0.0;
    }

    [self.tableView registerClass:KKFriendCell.class
           forCellReuseIdentifier:KKFriendCell.reuseIdentifier];
    [self.tableView registerClass:KKUserInfoCell.class
           forCellReuseIdentifier:KKUserInfoCell.reuseIdentifier];
    [self.tableView registerClass:KKInvitationCell.class
           forCellReuseIdentifier:KKInvitationCell.reuseIdentifier];
    [self.tableView registerClass:KKEmptyStateCell.class
           forCellReuseIdentifier:KKEmptyStateCell.reuseIdentifier];
    [self.tableView registerClass:UITableViewCell.class
           forCellReuseIdentifier:KKSearchEmptyCellIdentifier];

    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectZero];
    self.searchBar.delegate = self;
    self.searchBar.placeholder = @"想轉一筆給誰呢？";
    self.searchBar.searchBarStyle = UISearchBarStyleMinimal;
    self.searchBar.returnKeyType = UIReturnKeySearch;
    self.searchBar.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.searchBar.autocorrectionType = UITextAutocorrectionTypeNo;
    self.searchBar.backgroundColor = UIColor.systemBackgroundColor;

    self.refreshControl = [[UIRefreshControl alloc] init];
    [self.refreshControl addTarget:self
                            action:@selector(handlePullToRefresh)
                  forControlEvents:UIControlEventValueChanged];
    self.tableView.refreshControl = self.refreshControl;

    [self.view addSubview:self.tableView];

    UILayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [self.tableView.topAnchor constraintEqualToAnchor:safeArea.topAnchor],
        [self.tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.tableView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

- (void)setupLoadingView {
    self.loadingView = [[KKLoadingView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.loadingView];

    [NSLayoutConstraint activateConstraints:@[
        [self.loadingView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.loadingView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.loadingView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.loadingView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

- (void)setupViewModel {
    self.viewModel = [[KKFriendListViewModel alloc]
        initWithAPIClient:[[KKAPIClient alloc] init]];
}

#pragma mark - Data Loading

- (void)fetchInitialData {
    // 首次進入顯示 Loading，完成後呈現空好友情境。
    [self setLoading:YES];
    __weak typeof(self) weakSelf = self;
    [self.viewModel fetchInitialDataWithCompletion:^(NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (self == nil) { return; }
        // 展示用：保留短暫 Loading
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            [self setLoading:NO];
            if (error != nil) {
                [self showError:error];
                return;
            }
            [self renderCurrentState];
        });
    }];
}

- (void)handleAddFriendButtonTap {
    // 新增好友 按鈕：載入並合併 friend1、friend2。
    [self setLoading:YES];
    __weak typeof(self) weakSelf = self;
    [self.viewModel addFriendsWithCompletion:^(NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (self == nil) { return; }
        [self setLoading:NO];
        if (error != nil) {
            [self showError:error];
            return;
        }
        [self renderCurrentState];
    }];
}

- (void)handlePullToRefresh {
    // 下拉更新 切換展示情境。
    __weak typeof(self) weakSelf = self;
    [self.viewModel refreshDemoStateWithCompletion:^(NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (self == nil) { return; }

        [self.refreshControl endRefreshing];
        if (error != nil) {
            [self showError:error];
            return;
        }

        self.searchBar.text = nil;
        [self.searchBar resignFirstResponder];
        [self.viewModel filterFriendsWithKeyword:@""];
        [self renderCurrentState];
        [self.tableView setContentOffset:CGPointMake(0.0, -self.tableView.adjustedContentInset.top)
                                animated:YES];
    }];
}

#pragma mark - Rendering

- (void)renderCurrentState {
    [self.tableView reloadData];
}

- (void)setLoading:(BOOL)isLoading {
    self.tableView.userInteractionEnabled = !isLoading;

    if (isLoading) {
        [self.view bringSubviewToFront:self.loadingView];
        [self.loadingView startLoading];
    } else {
        [self.loadingView stopLoading];
    }
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return KKFriendListSectionTotal;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch ((KKFriendListSection)section) {
        case KKFriendListSectionUserInfo:
            return self.isSearching ? 0 : 1;

        case KKFriendListSectionInvitation:
            if (self.isSearching || !self.isInvitationSectionExpanded) {
                return 0;
            }
            return self.viewModel.invitationFriends.count;

        case KKFriendListSectionSearch:
            return 0;

        case KKFriendListSectionFriends:
            if (self.viewModel.demoState == KKFriendDemoStateEmpty) {
                return 1;
            }
            if (self.viewModel.displayedFriends.count == 0) {
                return 1;
            }
            return self.viewModel.displayedFriends.count;

        case KKFriendListSectionTotal:
            return 0;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    switch ((KKFriendListSection)indexPath.section) {
        case KKFriendListSectionUserInfo:
            return [self userInfoCellForTableView:tableView];

        case KKFriendListSectionInvitation:
            return [self invitationCellForTableView:tableView indexPath:indexPath];

        case KKFriendListSectionFriends:
            return [self friendOrEmptyCellForTableView:tableView indexPath:indexPath];

        case KKFriendListSectionSearch:
        case KKFriendListSectionTotal:
            return [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                          reuseIdentifier:nil];
    }
}

#pragma mark - Section Header

- (UIView *)tableView:(UITableView *)tableView
viewForHeaderInSection:(NSInteger)section {
    if (section == KKFriendListSectionInvitation &&
        !self.isSearching &&
        self.viewModel.invitationFriends.count > 0) {
        KKInvitationHeaderView *header = [[KKInvitationHeaderView alloc] initWithFrame:CGRectZero];
        [header configureWithCount:self.viewModel.invitationFriends.count
                         expanded:self.isInvitationSectionExpanded];

        __weak typeof(self) weakSelf = self;
        header.tapHandler = ^{
            [weakSelf handleInvitationHeaderTap];
        };
        return header;
    }

    if (section == KKFriendListSectionSearch) {
        UIView *container = [[UIView alloc] init];
        container.backgroundColor = UIColor.systemBackgroundColor;
        self.searchBar.frame = CGRectZero;
        self.searchBar.translatesAutoresizingMaskIntoConstraints = NO;
        [container addSubview:self.searchBar];

        [NSLayoutConstraint activateConstraints:@[
            [self.searchBar.topAnchor constraintEqualToAnchor:container.topAnchor],
            [self.searchBar.leadingAnchor constraintEqualToAnchor:container.leadingAnchor],
            [self.searchBar.trailingAnchor constraintEqualToAnchor:container.trailingAnchor],
            [self.searchBar.bottomAnchor constraintEqualToAnchor:container.bottomAnchor]
        ]];
        return container;
    }

    return [[UIView alloc] initWithFrame:CGRectZero];
}

- (CGFloat)tableView:(UITableView *)tableView
heightForHeaderInSection:(NSInteger)section {
    if (section == KKFriendListSectionInvitation &&
        !self.isSearching &&
        self.viewModel.invitationFriends.count > 0) {
        return 48.0;
    }

    if (section == KKFriendListSectionSearch) {
        return 56.0;
    }

    return CGFLOAT_MIN;
}

- (CGFloat)tableView:(UITableView *)tableView
heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

#pragma mark - Cell Builders

- (UITableViewCell *)userInfoCellForTableView:(UITableView *)tableView {
    KKUserInfoCell *cell = [tableView dequeueReusableCellWithIdentifier:
                            KKUserInfoCell.reuseIdentifier];
    [cell configureWithUser:self.viewModel.user];
    return cell;
}

// 邀請 Cell
- (UITableViewCell *)invitationCellForTableView:(UITableView *)tableView
                                      indexPath:(NSIndexPath *)indexPath {
    KKInvitationCell *cell = [tableView dequeueReusableCellWithIdentifier:
                              KKInvitationCell.reuseIdentifier];
    [cell configureWithFriend:self.viewModel.invitationFriends[indexPath.row]];

    __weak typeof(self) weakSelf = self;
    cell.acceptHandler = ^(NSString *friendID) {
        [weakSelf handleAcceptInvitationWithFriendID:friendID];
    };
    cell.rejectHandler = ^(NSString *friendID) {
        [weakSelf handleRejectInvitationWithFriendID:friendID];
    };
    return cell;
}

- (UITableViewCell *)friendOrEmptyCellForTableView:(UITableView *)tableView
                                         indexPath:(NSIndexPath *)indexPath {
    BOOL hasSearchKeyword = self.searchBar.text.length > 0;
    BOOL shouldShowSearchResultState = self.isSearching || hasSearchKeyword;

    if (self.viewModel.demoState == KKFriendDemoStateEmpty &&
        !shouldShowSearchResultState) {
        KKEmptyStateCell *cell = [tableView dequeueReusableCellWithIdentifier:
                                  KKEmptyStateCell.reuseIdentifier];
        __weak typeof(self) weakSelf = self;
        cell.addFriendHandler = ^{
            [weakSelf handleAddFriendButtonTap];
        };
        return cell;
    }

    if (self.viewModel.displayedFriends.count == 0) {
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:
                                 KKSearchEmptyCellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = UIColor.systemBackgroundColor;
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        cell.textLabel.textColor = UIColor.secondaryLabelColor;
        cell.textLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
        cell.textLabel.numberOfLines = 0;
        cell.textLabel.text = hasSearchKeyword ? @"找不到符合條件的好友" : @"目前沒有好友";
        return cell;
    }

    KKFriendCell *cell = [tableView dequeueReusableCellWithIdentifier:KKFriendCell.reuseIdentifier
                                                          forIndexPath:indexPath];
    [cell configureWithFriend:self.viewModel.displayedFriends[indexPath.row]];
    return cell;
}

#pragma mark - Invitation Actions

- (void)handleInvitationHeaderTap {
    self.isInvitationSectionExpanded = !self.isInvitationSectionExpanded;

    [UIView performWithoutAnimation:^{
        [self.tableView reloadData];
        [self.tableView layoutIfNeeded];
    }];
}

- (void)handleAcceptInvitationWithFriendID:(NSString *)friendID {
    [self.viewModel acceptInvitationWithFID:friendID];
    [self renderCurrentState];
}

- (void)handleRejectInvitationWithFriendID:(NSString *)friendID {
    [self.viewModel rejectInvitationWithFID:friendID];
    [self renderCurrentState];
}

#pragma mark - UISearchBarDelegate

- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
    if (!self.hasSavedSearchState) {
        self.contentOffsetBeforeSearching = self.tableView.contentOffset;
        self.contentInsetBeforeSearching = self.tableView.contentInset;
        self.hasSavedSearchState = YES;
    }

    self.isSearching = YES;

    // 延到下一次主執行緒更新，避免鍵盤動畫與列表排版同時進行。
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self.isSearching || !searchBar.isFirstResponder) {
            return;
        }

        [UIView performWithoutAnimation:^{
            [self.tableView reloadData];
            [self.tableView layoutIfNeeded];
        }];

        UIEdgeInsets searchingInset = self.tableView.contentInset;
        searchingInset.bottom = MAX(searchingInset.bottom,
                                    CGRectGetHeight(self.tableView.bounds) * 0.60);
        self.tableView.contentInset = searchingInset;
        self.tableView.scrollIndicatorInsets = searchingInset;

        [self scrollSearchBarBelowNavigationBarAnimated:YES];
    });
}

- (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar {
    self.isSearching = NO;

    if (!self.hasSavedSearchState) {
        return;
    }

    CGPoint originalOffset = self.contentOffsetBeforeSearching;
    UIEdgeInsets originalInset = self.contentInsetBeforeSearching;
    self.hasSavedSearchState = NO;

    [UIView performWithoutAnimation:^{
        self.tableView.contentInset = originalInset;
        self.tableView.scrollIndicatorInsets = originalInset;

        [self.tableView reloadData];
        [self.tableView layoutIfNeeded];
        [self.tableView setContentOffset:originalOffset animated:NO];
    }];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    [self.viewModel filterFriendsWithKeyword:searchText];

    [UIView performWithoutAnimation:^{
        [self.tableView reloadData];
        [self.tableView layoutIfNeeded];
    }];

    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.isSearching) {
            [self scrollSearchBarBelowNavigationBarAnimated:NO];
        }
    });
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

// 點擊搜尋框，畫⾯上推至搜尋框置頂至navigationBar下⽅
- (void)scrollSearchBarBelowNavigationBarAnimated:(BOOL)animated {
    [self.tableView layoutIfNeeded];

    CGRect headerRect = [self.tableView rectForHeaderInSection:KKFriendListSectionSearch];
    CGFloat minimumOffsetY = -self.tableView.adjustedContentInset.top;
    CGFloat targetY = CGRectGetMinY(headerRect) - self.tableView.adjustedContentInset.top;
    targetY = MAX(minimumOffsetY, targetY);

    [self.tableView setContentOffset:CGPointMake(0.0, targetY) animated:animated];
}

#pragma mark - Keyboard

- (void)setupKeyboardDismissGesture {
    UITapGestureRecognizer *gesture = [[UITapGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleBackgroundTap:)];
    gesture.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:gesture];
}

- (void)handleBackgroundTap:(UITapGestureRecognizer *)gesture {
    [self.view endEditing:YES];
}

#pragma mark - Error

- (void)showError:(NSError *)error {
    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"讀取失敗"
                         message:error.localizedDescription
                  preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"確定"
                                              style:UIAlertActionStyleDefault
                                            handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
