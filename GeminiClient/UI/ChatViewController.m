#import "ChatViewController.h"
#import "ChatStore.h"
#import "GeminiClientAPI.h"
#import "SettingsViewController.h"

@interface ChatViewController () <UITableViewDataSource, UITableViewDelegate, UITextViewDelegate, UITextFieldDelegate, SettingsViewControllerDelegate>

@property (nonatomic, strong) NSMutableArray *chats;
@property (nonatomic, copy) NSString *activeChatId;
@property (nonatomic, strong) NSString *searchQuery;

@property (nonatomic, strong) UIView *bgPatternView;
@property (nonatomic, strong) UIButton *menuBtn;
@property (nonatomic, strong) UIButton *composeBtn;
@property (nonatomic, strong) UIView *heroCard;
@property (nonatomic, strong) UILabel *greetingLabel;
@property (nonatomic, strong) UILabel *subGreetingLabel;
@property (nonatomic, strong) UITableView *chatTableView;

@property (nonatomic, strong) UIView *composerCard;
@property (nonatomic, strong) UITextView *promptView;
@property (nonatomic, strong) UILabel *placeholderLbl;
@property (nonatomic, strong) UIButton *plusBtn;
@property (nonatomic, strong) UIButton *modelPillBtn;
@property (nonatomic, strong) UIButton *micBtn;
@property (nonatomic, strong) UIButton *sendPillBtn;

@property (nonatomic, strong) UIView *drawerDimView;
@property (nonatomic, strong) UIView *drawerPanel;
@property (nonatomic, strong) UIButton *drawerMenuBtn;
@property (nonatomic, strong) UIButton *drawerComposeBtn;
@property (nonatomic, strong) UITextField *searchField;
@property (nonatomic, strong) UIButton *clearSearchBtn;
@property (nonatomic, strong) UITableView *historyTableView;
@property (nonatomic, strong) UIButton *settingsRowBtn;

@property (nonatomic, assign) BOOL drawerOpen;
@property (nonatomic, assign) BOOL sending;
@property (nonatomic, assign) CGFloat keyboardOverlap;

@end

@implementation ChatViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.searchQuery = @"";
    self.drawerOpen = NO;
    self.sending = NO;
    self.keyboardOverlap = 0.0;

    self.chats = [ChatStore loadChats];
    self.activeChatId = [ChatStore activeChatId];
    [self ensureActiveChat];

    [self buildMainScreen];
    [self buildDrawer];
    [self applyVisualTheme];
    [self layoutAll];
    [self refreshChatContent];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillChange:) name:UIKeyboardWillChangeFrameNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)buildMainScreen {
    self.bgPatternView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.bgPatternView.userInteractionEnabled = NO;
    [self.view addSubview:self.bgPatternView];

    for (int r = 0; r < 8; r++) {
        for (int c = 0; c < 4; c++) {
            UIView *star = [[UIView alloc] initWithFrame:CGRectMake(25 + c * 105, 85 + r * 105, 38, 38)];
            star.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.035];
            star.layer.cornerRadius = 19.0;
            star.tag = 7000 + r * 4 + c;
            [self.bgPatternView addSubview:star];
        }
    }

    self.menuBtn = [self makeCircleIconButton:@"☰" action:@selector(toggleDrawer)];
    [self.view addSubview:self.menuBtn];

    self.composeBtn = [self makeCircleIconButton:@"✎" action:@selector(newChatTapped)];
    [self.view addSubview:self.composeBtn];

    self.heroCard = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.heroCard];

    UIView *iconSquare = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 74, 74)];
    iconSquare.backgroundColor = [UIColor colorWithWhite:0.93 alpha:1.0];
    iconSquare.layer.cornerRadius = 18.0;
    iconSquare.tag = 101;
    [self.heroCard addSubview:iconSquare];

    for (int i = 0; i < 6; i++) {
        UIView *ray = [[UIView alloc] initWithFrame:CGRectMake(35, 11, 4, 52)];
        ray.backgroundColor = (i % 2 == 0) ? [UIColor colorWithRed:0.20 green:0.78 blue:0.45 alpha:1.0]
                                             : [UIColor colorWithRed:0.95 green:0.55 blue:0.15 alpha:1.0];
        ray.transform = CGAffineTransformMakeRotation(i * (M_PI / 6.0));
        [iconSquare addSubview:ray];
    }

    self.greetingLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.greetingLabel.text = @"Good evening";
    self.greetingLabel.font = [UIFont fontWithName:@"Georgia-Bold" size:32] ?: [UIFont boldSystemFontOfSize:32];
    self.greetingLabel.textAlignment = NSTextAlignmentCenter;
    [self.heroCard addSubview:self.greetingLabel];

    self.subGreetingLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.subGreetingLabel.text = @"What shall we explore today?";
    self.subGreetingLabel.font = [UIFont systemFontOfSize:16];
    self.subGreetingLabel.textAlignment = NSTextAlignmentCenter;
    [self.heroCard addSubview:self.subGreetingLabel];

    self.chatTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.chatTableView.dataSource = self;
    self.chatTableView.delegate = self;
    self.chatTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.chatTableView.backgroundColor = [UIColor clearColor];
    self.chatTableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    [self.view addSubview:self.chatTableView];

    self.composerCard = [[UIView alloc] initWithFrame:CGRectZero];
    self.composerCard.layer.cornerRadius = 22.0;
    self.composerCard.layer.borderWidth = 1.0;
    [self.view addSubview:self.composerCard];

    self.promptView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.promptView.font = [UIFont systemFontOfSize:16];
    self.promptView.backgroundColor = [UIColor clearColor];
    self.promptView.delegate = self;
    self.promptView.textContainerInset = UIEdgeInsetsMake(4, 2, 4, 2);
    [self.composerCard addSubview:self.promptView];

    self.placeholderLbl = [[UILabel alloc] initWithFrame:CGRectZero];
    self.placeholderLbl.text = @"Ask anything...";
    self.placeholderLbl.font = [UIFont systemFontOfSize:16];
    self.placeholderLbl.userInteractionEnabled = NO;
    [self.composerCard addSubview:self.placeholderLbl];

    self.plusBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.plusBtn setTitle:@"+" forState:UIControlStateNormal];
    self.plusBtn.titleLabel.font = [UIFont systemFontOfSize:22 weight:UIFontWeightLight];
    [self.plusBtn addTarget:self action:@selector(openSettingsTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.composerCard addSubview:self.plusBtn];

    self.modelPillBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.modelPillBtn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    self.modelPillBtn.layer.cornerRadius = 15.0;
    [self.modelPillBtn addTarget:self action:@selector(cycleModelTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.composerCard addSubview:self.modelPillBtn];

    self.micBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.micBtn setTitle:@"🎤" forState:UIControlStateNormal];
    self.micBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    [self.micBtn addTarget:self action:@selector(focusInputTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.composerCard addSubview:self.micBtn];

    self.sendPillBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.sendPillBtn setTitle:@"↑" forState:UIControlStateNormal];
    self.sendPillBtn.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    self.sendPillBtn.layer.cornerRadius = 17.0;
    [self.sendPillBtn addTarget:self action:@selector(sendTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.composerCard addSubview:self.sendPillBtn];
}

- (UIButton *)makeCircleIconButton:(NSString *)title action:(SEL)sel {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(0, 0, 44, 44);
    btn.layer.cornerRadius = 22.0;
    btn.layer.borderWidth = 1.0;
    [btn setTitle:title forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
    [btn addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

- (void)buildDrawer {
    self.drawerDimView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.drawerDimView.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.45];
    self.drawerDimView.hidden = YES;
    UITapGestureRecognizer *dimTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(closeDrawer)];
    [self.drawerDimView addGestureRecognizer:dimTap];
    [self.view addSubview:self.drawerDimView];

    self.drawerPanel = [[UIView alloc] initWithFrame:CGRectZero];
    self.drawerPanel.layer.borderWidth = 0.5;
    [self.view addSubview:self.drawerPanel];

    self.drawerMenuBtn = [self makeCircleIconButton:@"☰" action:@selector(closeDrawer)];
    [self.drawerPanel addSubview:self.drawerMenuBtn];

    self.drawerComposeBtn = [self makeCircleIconButton:@"✎" action:@selector(newChatFromDrawer)];
    [self.drawerPanel addSubview:self.drawerComposeBtn];

    self.searchField = [[UITextField alloc] initWithFrame:CGRectZero];
    self.searchField.font = [UIFont systemFontOfSize:15];
    self.searchField.delegate = self;
    self.searchField.returnKeyType = UIReturnKeySearch;
    self.searchField.layer.cornerRadius = 11.0;
    self.searchField.layer.borderWidth = 1.0;
    [self.searchField addTarget:self action:@selector(searchChanged:) forControlEvents:UIControlEventEditingChanged];
    UIView *sPad = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 28, 36)];
    UILabel *mag = [[UILabel alloc] initWithFrame:CGRectMake(8, 8, 18, 20)];
    mag.text = @"🔍";
    mag.font = [UIFont systemFontOfSize:13];
    [sPad addSubview:mag];
    self.searchField.leftView = sPad;
    self.searchField.leftViewMode = UITextFieldViewModeAlways;
    [self.drawerPanel addSubview:self.searchField];

    self.clearSearchBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.clearSearchBtn setTitle:@"✕" forState:UIControlStateNormal];
    self.clearSearchBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    self.clearSearchBtn.layer.cornerRadius = 18.0;
    [self.clearSearchBtn addTarget:self action:@selector(clearSearchTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.drawerPanel addSubview:self.clearSearchBtn];

    self.historyTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.historyTableView.dataSource = self;
    self.historyTableView.delegate = self;
    self.historyTableView.backgroundColor = [UIColor clearColor];
    self.historyTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.drawerPanel addSubview:self.historyTableView];

    self.settingsRowBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.settingsRowBtn.layer.cornerRadius = 14.0;
    self.settingsRowBtn.layer.borderWidth = 1.0;
    [self.settingsRowBtn addTarget:self action:@selector(openSettingsFromDrawer) forControlEvents:UIControlEventTouchUpInside];

    UILabel *gear = [[UILabel alloc] initWithFrame:CGRectMake(14, 11, 24, 24)];
    gear.text = @"⚙";
    gear.font = [UIFont systemFontOfSize:18];
    gear.textColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
    [self.settingsRowBtn addSubview:gear];

    UILabel *setTitle = [[UILabel alloc] initWithFrame:CGRectMake(44, 11, 140, 24)];
    setTitle.text = @"Settings";
    setTitle.font = [UIFont boldSystemFontOfSize:16];
    setTitle.textColor = [UIColor whiteColor];
    [self.settingsRowBtn addSubview:setTitle];

    UILabel *rightChev = [[UILabel alloc] initWithFrame:CGRectMake(0, 11, 16, 24)];
    rightChev.text = @">";
    rightChev.font = [UIFont systemFontOfSize:18];
    rightChev.textColor = [UIColor whiteColor];
    rightChev.tag = 601;
    [self.settingsRowBtn addSubview:rightChev];

    [self.drawerPanel addSubview:self.settingsRowBtn];
}

- (BOOL)isDarkActive {
    if ([ChatStore autoTheme]) {
        NSCalendar *cal = [NSCalendar currentCalendar];
        NSInteger hour = [cal component:NSCalendarUnitHour fromDate:[NSDate date]];
        return (hour >= 18 || hour < 6);
    }
    return [[ChatStore themeMode] isEqualToString:@"dark"];
}

- (void)applyVisualTheme {
    BOOL dark = [self isDarkActive];
    UIColor *bgCol = dark ? [UIColor colorWithRed:0.05 green:0.15 blue:0.14 alpha:1.0]
                          : [UIColor colorWithRed:0.12 green:0.58 blue:0.50 alpha:1.0];
    UIColor *cardCol = dark ? [UIColor colorWithRed:0.08 green:0.21 blue:0.19 alpha:1.0]
                            : [UIColor colorWithRed:0.16 green:0.65 blue:0.56 alpha:1.0];
    UIColor *pillCol = dark ? [UIColor colorWithRed:0.12 green:0.27 blue:0.24 alpha:1.0]
                            : [UIColor colorWithRed:0.11 green:0.49 blue:0.42 alpha:1.0];
    UIColor *accent = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];

    self.view.backgroundColor = bgCol;
    self.bgPatternView.backgroundColor = bgCol;

    NSArray *topBtns = @[self.menuBtn, self.composeBtn, self.drawerMenuBtn, self.drawerComposeBtn];
    for (UIButton *b in topBtns) {
        b.backgroundColor = cardCol;
        b.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.16].CGColor;
        [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    }

    self.greetingLabel.textColor = [UIColor whiteColor];
    self.subGreetingLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.78];

    self.composerCard.backgroundColor = cardCol;
    self.composerCard.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.16].CGColor;
    self.promptView.textColor = [UIColor whiteColor];
    self.placeholderLbl.textColor = [UIColor colorWithWhite:1.0 alpha:0.62];

    [self.plusBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.modelPillBtn.backgroundColor = pillCol;
    [self.modelPillBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.micBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

    self.sendPillBtn.backgroundColor = pillCol;
    [self.sendPillBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

    self.drawerPanel.backgroundColor = dark ? [UIColor colorWithRed:0.06 green:0.16 blue:0.15 alpha:0.98]
                                            : [UIColor colorWithRed:0.11 green:0.52 blue:0.45 alpha:0.98];
    self.drawerPanel.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.12].CGColor;

    self.searchField.backgroundColor = pillCol;
    self.searchField.textColor = [UIColor whiteColor];
    self.searchField.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.15].CGColor;
    self.searchField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Search"
                                                                            attributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:1.0 alpha:0.62]}];

    self.clearSearchBtn.backgroundColor = pillCol;
    [self.clearSearchBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

    self.settingsRowBtn.backgroundColor = cardCol;
    self.settingsRowBtn.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.16].CGColor;

    NSString *m = [ChatStore modelName];
    NSString *shortM = [m containsString:@"lite"] ? @"FlashLite ⌄" : ([m containsString:@"3"] ? @"Flash3 ⌄" : @"Flash ⌄");
    [self.modelPillBtn setTitle:shortM forState:UIControlStateNormal];
    self.sendPillBtn.tintColor = accent;
}

- (void)layoutAll {
    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);
    CGFloat topPad = 24.0;

    self.bgPatternView.frame = CGRectMake(0, 0, w, h);
    self.menuBtn.frame = CGRectMake(16, topPad, 44, 44);
    self.composeBtn.frame = CGRectMake(w - 60, topPad, 44, 44);

    CGFloat cardW = w - 28.0;
    CGSize fit = [self.promptView sizeThatFits:CGSizeMake(cardW - 28.0, 72.0)];
    CGFloat textH = MIN(72.0, MAX(32.0, ceil(fit.height)));
    CGFloat cardH = textH + 54.0;
    CGFloat bottomY = h - self.keyboardOverlap - 12.0;
    CGFloat cardY = bottomY - cardH;

    self.composerCard.frame = CGRectMake(14, cardY, cardW, cardH);
    self.promptView.frame = CGRectMake(14, 10, cardW - 28, textH);
    self.placeholderLbl.frame = CGRectMake(16, 13, cardW - 36, 22);

    CGFloat rowY = cardH - 42.0;
    self.plusBtn.frame = CGRectMake(12, rowY, 34, 34);
    self.modelPillBtn.frame = CGRectMake(50, rowY + 2, 102, 30);
    self.sendPillBtn.frame = CGRectMake(cardW - 46, rowY, 34, 34);
    self.micBtn.frame = CGRectMake(cardW - 84, rowY, 34, 34);

    CGFloat contentTop = topPad + 54.0;
    CGFloat contentH = MAX(60.0, cardY - contentTop - 8.0);
    self.chatTableView.frame = CGRectMake(0, contentTop, w, contentH);

    CGFloat heroW = MIN(340.0, w - 32.0);
    CGFloat heroH = 162.0;
    CGFloat heroY = contentTop + MAX(16.0, (contentH - heroH) * 0.36);
    self.heroCard.frame = CGRectMake((w - heroW) * 0.5, heroY, heroW, heroH);
    [self.heroCard viewWithTag:101].frame = CGRectMake((heroW - 74.0) * 0.5, 0, 74, 74);
    self.greetingLabel.frame = CGRectMake(0, 84, heroW, 38);
    self.subGreetingLabel.frame = CGRectMake(0, 126, heroW, 24);

    CGFloat drawerW = MIN(312.0, w * 0.80);
    self.drawerDimView.frame = CGRectMake(0, 0, w, h);
    self.drawerPanel.frame = CGRectMake(self.drawerOpen ? 0 : -drawerW, 0, drawerW, h);
    self.drawerMenuBtn.frame = CGRectMake(16, topPad, 44, 44);
    self.drawerComposeBtn.frame = CGRectMake(drawerW - 60, topPad, 44, 44);

    CGFloat searchY = topPad + 56.0;
    CGFloat clearSize = 36.0;
    self.searchField.frame = CGRectMake(16, searchY, drawerW - 32 - clearSize - 10, 36);
    self.clearSearchBtn.frame = CGRectMake(drawerW - 16 - clearSize, searchY, clearSize, clearSize);

    CGFloat setH = 46.0;
    CGFloat setY = h - setH - 22.0;
    self.settingsRowBtn.frame = CGRectMake(14, setY, drawerW - 28, setH);
    [self.settingsRowBtn viewWithTag:601].frame = CGRectMake(drawerW - 54, 11, 16, 24);

    CGFloat histTop = searchY + 46.0;
    self.historyTableView.frame = CGRectMake(0, histTop, drawerW, MAX(40.0, setY - histTop - 10.0));
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layoutAll];
}

- (NSArray *)filteredChats {
    if (self.searchQuery.length == 0) return self.chats;
    NSMutableArray *res = [NSMutableArray array];
    for (NSDictionary *c in self.chats) {
        NSString *t = c[@"title"] ?: @"";
        if ([t rangeOfString:self.searchQuery options:NSCaseInsensitiveSearch].location != NSNotFound) {
            [res addObject:c];
        }
    }
    return res;
}

- (void)refreshChatContent {
    NSMutableDictionary *cur = [self currentChat];
    NSArray *msgs = cur[@"messages"];
    BOOL hasMsgs = (msgs.count > 0);
    self.heroCard.hidden = hasMsgs;
    self.chatTableView.hidden = !hasMsgs;
    self.placeholderLbl.hidden = (self.promptView.text.length > 0);
    [self.chatTableView reloadData];
    [self.historyTableView reloadData];
}

- (void)ensureActiveChat {
    NSMutableDictionary *found = nil;
    for (NSMutableDictionary *c in self.chats) {
        if ([c[@"id"] isEqualToString:self.activeChatId]) {
            found = c;
            break;
        }
    }
    if (!found) {
        if (self.chats.count > 0) {
            found = self.chats.firstObject;
            self.activeChatId = found[@"id"];
        } else {
            found = [ChatStore createNewChat];
            [self.chats insertObject:found atIndex:0];
            self.activeChatId = found[@"id"];
        }
        [ChatStore setActiveChatId:self.activeChatId];
        [ChatStore saveChats:self.chats];
    }
}

- (NSMutableDictionary *)currentChat {
    [self ensureActiveChat];
    for (NSMutableDictionary *c in self.chats) {
        if ([c[@"id"] isEqualToString:self.activeChatId]) return c;
    }
    return self.chats.firstObject;
}

- (void)toggleDrawer {
    if (self.drawerOpen) [self closeDrawer];
    else [self openDrawer];
}

- (void)openDrawer {
    self.drawerOpen = YES;
    self.drawerDimView.hidden = NO;
    [self.historyTableView reloadData];
    [UIView animateWithDuration:0.22 animations:^{
        [self layoutAll];
    }];
}

- (void)closeDrawer {
    self.drawerOpen = NO;
    [UIView animateWithDuration:0.22 animations:^{
        [self layoutAll];
    } completion:^(BOOL finished) {
        self.drawerDimView.hidden = YES;
    }];
}

- (void)newChatTapped {
    NSMutableDictionary *c = [ChatStore createNewChat];
    [self.chats insertObject:c atIndex:0];
    self.activeChatId = c[@"id"];
    [ChatStore setActiveChatId:self.activeChatId];
    [ChatStore saveChats:self.chats];
    [self refreshChatContent];
}

- (void)newChatFromDrawer {
    [self newChatTapped];
    [self closeDrawer];
}

- (void)searchChanged:(UITextField *)tf {
    self.searchQuery = tf.text ?: @"";
    [self.historyTableView reloadData];
}

- (void)clearSearchTapped {
    self.searchQuery = @"";
    self.searchField.text = @"";
    [self.historyTableView reloadData];
}

- (void)focusInputTapped {
    [self.promptView becomeFirstResponder];
}

- (void)cycleModelTapped {
    NSArray *models = @[@"gemini-2.5-flash-lite", @"gemini-2.5-flash", @"gemini-3-flash-preview"];
    NSInteger idx = ([models indexOfObject:[ChatStore modelName]] + 1) % models.count;
    [ChatStore setModelName:models[idx]];
    [self applyVisualTheme];
}

- (void)openSettingsTapped {
    SettingsViewController *svc = [[SettingsViewController alloc] init];
    svc.delegate = self;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:svc];
    nav.navigationBar.translucent = NO;
    nav.navigationBar.barTintColor = [UIColor colorWithRed:0.06 green:0.18 blue:0.17 alpha:1.0];
    nav.navigationBar.tintColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
    nav.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)openSettingsFromDrawer {
    [self closeDrawer];
    [self openSettingsTapped];
}

- (void)settingsDidSave:(SettingsViewController *)vc {
    [self applyVisualTheme];
}

- (void)textViewDidChange:(UITextView *)textView {
    self.placeholderLbl.hidden = (textView.text.length > 0);
    [UIView animateWithDuration:0.12 animations:^{
        [self layoutAll];
    }];
}

- (void)sendTapped {
    if (self.sending) return;
    NSString *text = [self.promptView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (text.length == 0) return;

    NSString *key = [ChatStore apiKey];
    if (key.length == 0) {
        [self openSettingsTapped];
        return;
    }

    NSMutableDictionary *chat = [self currentChat];
    NSMutableArray *msgs = chat[@"messages"];
    [msgs addObject:@{ @"role": @"user", @"text": text }];
    if ([chat[@"title"] isEqualToString:@"Trò chuyện mới"]) {
        chat[@"title"] = text.length > 30 ? [[text substringToIndex:30] stringByAppendingString:@"..."] : text;
    }

    self.promptView.text = @"";
    self.placeholderLbl.hidden = NO;
    self.sending = YES;
    self.sendPillBtn.enabled = NO;
    [ChatStore saveChats:self.chats];
    [self layoutAll];
    [self refreshChatContent];

    __weak typeof(self) weakSelf = self;
    [GeminiClientAPI sendMessages:msgs
                           apiKey:key
                            model:[ChatStore modelName]
                       completion:^(NSString * _Nullable reply, NSError * _Nullable error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        strongSelf.sending = NO;
        strongSelf.sendPillBtn.enabled = YES;

        NSString *out = error ? [NSString stringWithFormat:@"Lỗi: %@", error.localizedDescription] : (reply ?: @"");
        [msgs addObject:@{ @"role": @"assistant", @"text": out }];
        [ChatStore saveChats:strongSelf.chats];
        [strongSelf refreshChatContent];
        NSArray *all = [strongSelf currentChat][@"messages"];
        if (all.count > 0 && !strongSelf.chatTableView.hidden) {
            NSIndexPath *idx = [NSIndexPath indexPathForRow:all.count - 1 inSection:0];
            [strongSelf.chatTableView scrollToRowAtIndexPath:idx atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        }
    }];
}

- (void)keyboardWillChange:(NSNotification *)note {
    CGRect endFrame = [note.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGRect localFrame = [self.view convertRect:endFrame fromView:nil];
    self.keyboardOverlap = MAX(0.0, CGRectGetMaxY(self.view.bounds) - CGRectGetMinY(localFrame));
    NSTimeInterval dur = [note.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    [UIView animateWithDuration:(dur > 0 ? dur : 0.25) animations:^{
        [self layoutAll];
    }];
}

#pragma mark - TableView DataSource & Delegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.historyTableView) {
        return [self filteredChats].count;
    }
    NSArray *msgs = [self currentChat][@"messages"];
    return msgs.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.historyTableView) {
        return 52.0;
    }
    NSArray *msgs = [self currentChat][@"messages"];
    NSDictionary *m = msgs[indexPath.row];
    NSString *text = m[@"text"] ?: @"";
    CGFloat maxW = CGRectGetWidth(tableView.bounds) * 0.78 - 24.0;
    CGRect rect = [text boundingRectWithSize:CGSizeMake(maxW, CGFLOAT_MAX)
                                    options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                 attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                    context:nil];
    return MAX(46.0, ceil(rect.size.height) + 22.0);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.historyTableView) {
        static NSString *hid = @"HistCell";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:hid];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:hid];
            cell.backgroundColor = [UIColor clearColor];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.textLabel.textColor = [UIColor whiteColor];
            cell.textLabel.font = [UIFont systemFontOfSize:16];
        }
        NSDictionary *c = [self filteredChats][indexPath.row];
        cell.textLabel.text = c[@"title"] ?: @"Trò chuyện mới";
        return cell;
    }

    static NSString *cid = @"ChatMsgCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cid];
    UILabel *bubble = nil;
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cid];
        cell.backgroundColor = [UIColor clearColor];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        bubble = [[UILabel alloc] initWithFrame:CGRectZero];
        bubble.tag = 9901;
        bubble.numberOfLines = 0;
        bubble.font = [UIFont systemFontOfSize:15];
        bubble.layer.cornerRadius = 15.0;
        bubble.layer.masksToBounds = YES;
        [cell.contentView addSubview:bubble];
    } else {
        bubble = [cell.contentView viewWithTag:9901];
    }

    NSArray *msgs = [self currentChat][@"messages"];
    NSDictionary *m = msgs[indexPath.row];
    BOOL isUser = [m[@"role"] isEqualToString:@"user"];
    NSString *text = m[@"text"] ?: @"";

    CGFloat rowW = CGRectGetWidth(tableView.bounds);
    CGFloat maxBubbleW = rowW * 0.78;
    CGSize sz = [text boundingRectWithSize:CGSizeMake(maxBubbleW - 24.0, CGFLOAT_MAX)
                                  options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                               attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                  context:nil].size;

    CGFloat bw = MIN(maxBubbleW, MAX(44.0, ceil(sz.width) + 24.0));
    CGFloat bh = ceil(sz.height) + 14.0;
    CGFloat bx = isUser ? (rowW - bw - 14.0) : 14.0;
    bubble.frame = CGRectMake(bx, 4.0, bw, bh);
    bubble.text = text;
    bubble.backgroundColor = isUser ? [UIColor colorWithRed:0.18 green:0.78 blue:0.48 alpha:1.0]
                                    : [UIColor colorWithRed:0.08 green:0.22 blue:0.20 alpha:0.95];
    bubble.textColor = [UIColor whiteColor];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.historyTableView) {
        NSDictionary *c = [self filteredChats][indexPath.row];
        NSString *cid = c[@"id"];
        if (cid.length > 0) {
            self.activeChatId = cid;
            [ChatStore setActiveChatId:cid];
            [self refreshChatContent];
            [self closeDrawer];
        }
    }
}

@end
