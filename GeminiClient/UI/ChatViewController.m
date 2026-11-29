#import "ChatViewController.h"
#import "ChatStore.h"
#import "GeminiClientAPI.h"
#import "SettingsViewController.h"
#import "ModelPickerViewController.h"

@interface ChatViewController () <UITableViewDataSource, UITableViewDelegate, UITextViewDelegate, UITextFieldDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate, SettingsViewControllerDelegate, ModelPickerViewControllerDelegate>

@property (nonatomic, strong) NSMutableArray *chats;
@property (nonatomic, copy) NSString *activeChatId;
@property (nonatomic, strong) NSString *searchQuery;
@property (nonatomic, strong) NSString *pendingImageName;
@property (nonatomic, strong) UIImage *pendingImage;

@property (nonatomic, strong) UIView *bgPatternView;
@property (nonatomic, strong) UIButton *menuBtn;
@property (nonatomic, strong) UIButton *themeToggleBtn;
@property (nonatomic, strong) UIButton *composeBtn;
@property (nonatomic, strong) UIView *heroCard;
@property (nonatomic, strong) UIImageView *heroBoltImgView;
@property (nonatomic, strong) UILabel *greetingLabel;
@property (nonatomic, strong) UILabel *subGreetingLabel;
@property (nonatomic, strong) UITableView *chatTableView;

@property (nonatomic, strong) UIView *composerCard;
@property (nonatomic, strong) UIView *attachmentBar;
@property (nonatomic, strong) UIImageView *attachmentThumbView;
@property (nonatomic, strong) UILabel *attachmentNameLbl;
@property (nonatomic, strong) UIButton *removeAttachmentBtn;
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
    [self updateTimeGreeting];
    [self applyVisualTheme];
    [self layoutAll];
    [self refreshChatContent];

    UITapGestureRecognizer *dismissTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleOutsideTap:)];
    dismissTap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:dismissTap];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillChange:) name:UIKeyboardWillChangeFrameNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)handleOutsideTap:(UITapGestureRecognizer *)tap {
    if ([self.promptView isFirstResponder]) {
        CGPoint pt = [tap locationInView:self.composerCard];
        if (!CGRectContainsPoint(self.composerCard.bounds, pt)) {
            [self.promptView resignFirstResponder];
        }
    }
    if ([self.searchField isFirstResponder]) {
        CGPoint pt = [tap locationInView:self.searchField];
        if (!CGRectContainsPoint(self.searchField.bounds, pt)) {
            [self.searchField resignFirstResponder];
        }
    }
}

- (NSString *)currentTimeGreetingText {
    NSInteger hour = [[NSCalendar currentCalendar] component:NSCalendarUnitHour fromDate:[NSDate date]];
    if (hour >= 5 && hour < 12) {
        return @"Good morning";
    } else if (hour >= 12 && hour < 18) {
        return @"Good afternoon";
    } else {
        return @"Good evening";
    }
}

- (void)updateTimeGreeting {
    self.greetingLabel.text = [self currentTimeGreetingText];
}

- (UIImage *)loadHarmonyBoltImage {
    NSString *p = [[NSBundle mainBundle] pathForResource:@"harmony_bolt" ofType:@"png"];
    if (p.length > 0) {
        UIImage *im = [UIImage imageWithContentsOfFile:p];
        if (im) return im;
    }
    return nil;
}

- (void)buildMainScreen {
    self.bgPatternView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.bgPatternView.userInteractionEnabled = NO;
    [self.view addSubview:self.bgPatternView];

    // Background pattern uses 4-point star motifs (removed previous lightning bolt background pattern)
    for (int r = 0; r < 8; r++) {
        for (int c = 0; c < 4; c++) {
            UILabel *starGlyph = [[UILabel alloc] initWithFrame:CGRectMake(25 + c * 105, 85 + r * 105, 38, 38)];
            starGlyph.text = @"✦";
            starGlyph.textAlignment = NSTextAlignmentCenter;
            starGlyph.font = [UIFont systemFontOfSize:24];
            starGlyph.textColor = [UIColor colorWithWhite:1.0 alpha:0.045];
            starGlyph.tag = 7000 + r * 4 + c;
            [self.bgPatternView addSubview:starGlyph];
        }
    }

    self.menuBtn = [self makeCircleIconButton:@"☰" action:@selector(toggleDrawer)];
    [self.view addSubview:self.menuBtn];

    self.themeToggleBtn = [self makeCircleIconButton:@"☀" action:@selector(quickToggleLightDark)];
    [self.view addSubview:self.themeToggleBtn];

    self.composeBtn = [self makeCircleIconButton:@"✎" action:@selector(newChatTapped)];
    [self.view addSubview:self.composeBtn];

    self.heroCard = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.heroCard];

    UIView *iconSquare = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 78, 78)];
    iconSquare.backgroundColor = [UIColor colorWithWhite:0.95 alpha:1.0];
    iconSquare.layer.cornerRadius = 20.0;
    iconSquare.layer.shadowColor = [UIColor blackColor].CGColor;
    iconSquare.layer.shadowOpacity = 0.22;
    iconSquare.layer.shadowRadius = 8.0;
    iconSquare.layer.shadowOffset = CGSizeMake(0, 4);
    iconSquare.tag = 101;
    [self.heroCard addSubview:iconSquare];

    self.heroBoltImgView = [[UIImageView alloc] initWithFrame:CGRectMake(7, 7, 64, 64)];
    self.heroBoltImgView.contentMode = UIViewContentModeScaleAspectFit;
    self.heroBoltImgView.image = [self loadHarmonyBoltImage];
    [iconSquare addSubview:self.heroBoltImgView];

    self.greetingLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.greetingLabel.text = [self currentTimeGreetingText];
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

    self.attachmentBar = [[UIView alloc] initWithFrame:CGRectZero];
    self.attachmentBar.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    self.attachmentBar.layer.cornerRadius = 12.0;
    self.attachmentBar.hidden = YES;
    [self.composerCard addSubview:self.attachmentBar];

    self.attachmentThumbView = [[UIImageView alloc] initWithFrame:CGRectZero];
    self.attachmentThumbView.contentMode = UIViewContentModeScaleAspectFill;
    self.attachmentThumbView.layer.cornerRadius = 8.0;
    self.attachmentThumbView.clipsToBounds = YES;
    [self.attachmentBar addSubview:self.attachmentThumbView];

    self.attachmentNameLbl = [[UILabel alloc] initWithFrame:CGRectZero];
    self.attachmentNameLbl.text = @"Ảnh đính kèm";
    self.attachmentNameLbl.textColor = [UIColor whiteColor];
    self.attachmentNameLbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    [self.attachmentBar addSubview:self.attachmentNameLbl];

    self.removeAttachmentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.removeAttachmentBtn setTitle:@"✕" forState:UIControlStateNormal];
    [self.removeAttachmentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.removeAttachmentBtn addTarget:self action:@selector(clearAttachment) forControlEvents:UIControlEventTouchUpInside];
    [self.attachmentBar addSubview:self.removeAttachmentBtn];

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
    [self.plusBtn addTarget:self action:@selector(plusMenuTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.composerCard addSubview:self.plusBtn];

    self.modelPillBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.modelPillBtn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    self.modelPillBtn.layer.cornerRadius = 15.0;
    [self.modelPillBtn addTarget:self action:@selector(openModelSheetTapped) forControlEvents:UIControlEventTouchUpInside];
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

- (void)quickToggleLightDark {
    [ChatStore setAutoTheme:NO];
    BOOL nextDark = ![self isDarkActive];
    [ChatStore setThemeMode:(nextDark ? @"dark" : @"light")];
    [self applyVisualTheme];
    [self.chatTableView reloadData];
    [self.historyTableView reloadData];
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

    [self updateTimeGreeting];
    [self.themeToggleBtn setTitle:(dark ? @"☀" : @"🌙") forState:UIControlStateNormal];

    self.view.backgroundColor = bgCol;
    self.bgPatternView.backgroundColor = bgCol;

    for (UIView *sub in self.bgPatternView.subviews) {
        if ([sub isKindOfClass:[UILabel class]]) {
            ((UILabel *)sub).textColor = [UIColor colorWithWhite:(dark ? 1.0 : 1.0) alpha:(dark ? 0.045 : 0.08)];
        }
    }

    NSArray *topBtns = @[self.menuBtn, self.themeToggleBtn, self.composeBtn, self.drawerMenuBtn, self.drawerComposeBtn];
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
    NSString *shortM = [m containsString:@"lite"] ? @"FlashLite ⌄" : ([m containsString:@"3.8"] ? @"3.8 Flash ⌄" : @"Flash ⌄");
    [self.modelPillBtn setTitle:shortM forState:UIControlStateNormal];
    self.sendPillBtn.tintColor = accent;
}

- (void)layoutAll {
    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);
    CGFloat topPad = 24.0;

    self.bgPatternView.frame = CGRectMake(0, 0, w, h);
    self.menuBtn.frame = CGRectMake(16, topPad, 44, 44);
    self.themeToggleBtn.frame = CGRectMake(w - 108, topPad, 44, 44);
    self.composeBtn.frame = CGRectMake(w - 60, topPad, 44, 44);

    BOOL hasAtt = (self.pendingImage != nil);
    CGFloat attH = hasAtt ? 50.0 : 0.0;
    CGFloat attTop = hasAtt ? 10.0 : 0.0;

    CGFloat cardW = w - 28.0;
    CGSize fit = [self.promptView sizeThatFits:CGSizeMake(cardW - 28.0, 72.0)];
    CGFloat textH = MIN(72.0, MAX(32.0, ceil(fit.height)));
    CGFloat cardH = attTop + attH + textH + 54.0;
    CGFloat bottomY = h - self.keyboardOverlap - 12.0;
    CGFloat cardY = bottomY - cardH;

    self.composerCard.frame = CGRectMake(14, cardY, cardW, cardH);
    self.attachmentBar.hidden = !hasAtt;
    self.attachmentBar.frame = CGRectMake(12, attTop, cardW - 24, attH);
    self.attachmentThumbView.frame = CGRectMake(6, 5, 40, 40);
    self.attachmentNameLbl.frame = CGRectMake(54, 14, cardW - 108, 22);
    self.removeAttachmentBtn.frame = CGRectMake(cardW - 60, 8, 32, 34);

    CGFloat promptY = attTop + attH + 8.0;
    self.promptView.frame = CGRectMake(14, promptY, cardW - 28, textH);
    self.placeholderLbl.frame = CGRectMake(16, promptY + 3, cardW - 36, 22);

    CGFloat rowY = cardH - 42.0;
    self.plusBtn.frame = CGRectMake(12, rowY, 34, 34);
    self.modelPillBtn.frame = CGRectMake(50, rowY + 2, 108, 30);
    self.sendPillBtn.frame = CGRectMake(cardW - 46, rowY, 34, 34);
    self.micBtn.frame = CGRectMake(cardW - 84, rowY, 34, 34);

    CGFloat contentTop = topPad + 54.0;
    CGFloat contentH = MAX(60.0, cardY - contentTop - 8.0);
    self.chatTableView.frame = CGRectMake(0, contentTop, w, contentH);

    CGFloat heroW = MIN(340.0, w - 32.0);
    CGFloat heroH = 166.0;
    CGFloat heroY = contentTop + MAX(16.0, (contentH - heroH) * 0.36);
    self.heroCard.frame = CGRectMake((w - heroW) * 0.5, heroY, heroW, heroH);
    [self.heroCard viewWithTag:101].frame = CGRectMake((heroW - 78.0) * 0.5, 0, 78, 78);
    self.greetingLabel.frame = CGRectMake(0, 88, heroW, 38);
    self.subGreetingLabel.frame = CGRectMake(0, 130, heroW, 24);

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
    [self updateTimeGreeting];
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

- (void)plusMenuTapped {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [ac addAction:[UIAlertAction actionWithTitle:@"Chọn ảnh từ thư viện" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self presentImagePickerSource:UIImagePickerControllerSourceTypePhotoLibrary];
    }]];
    if ([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        [ac addAction:[UIAlertAction actionWithTitle:@"Chụp ảnh" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self presentImagePickerSource:UIImagePickerControllerSourceTypeCamera];
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:@"Cài đặt API & Giao diện" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self openSettingsTapped];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)presentImagePickerSource:(UIImagePickerControllerSourceType)source {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.sourceType = source;
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {
    UIImage *img = info[UIImagePickerControllerEditedImage] ?: info[UIImagePickerControllerOriginalImage];
    if (img) {
        NSData *jpg = UIImageJPEGRepresentation(img, 0.80);
        NSString *savedName = [ChatStore savePickedImageData:jpg];
        self.pendingImage = img;
        self.pendingImageName = savedName;
        self.attachmentThumbView.image = img;
        self.attachmentNameLbl.text = savedName ?: @"Ảnh đính kèm";
        [self layoutAll];
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)clearAttachment {
    self.pendingImage = nil;
    self.pendingImageName = nil;
    self.attachmentThumbView.image = nil;
    [self layoutAll];
}

- (void)openModelSheetTapped {
    ModelPickerViewController *mvc = [[ModelPickerViewController alloc] init];
    mvc.delegate = self;
    mvc.sheetMode = YES;
    mvc.modalPresentationStyle = UIModalPresentationOverCurrentContext;
    mvc.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    [self presentViewController:mvc animated:YES completion:nil];
}

- (void)modelPickerDidFinish:(ModelPickerViewController *)vc {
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
    [self.promptView resignFirstResponder];
    NSString *text = [self.promptView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    BOOL hasImg = (self.pendingImageName.length > 0);
    if (text.length == 0 && !hasImg) return;

    NSString *key = [ChatStore apiKey];
    if (key.length == 0) {
        [self openSettingsTapped];
        return;
    }

    NSMutableDictionary *chat = [self currentChat];
    NSMutableArray *msgs = chat[@"messages"];
    NSMutableDictionary *userMsg = [@{
        @"role": @"user",
        @"text": text ?: @""
    } mutableCopy];
    if (hasImg) {
        userMsg[@"imageName"] = self.pendingImageName;
    }
    [msgs addObject:userMsg];

    NSString *titleSeed = text.length > 0 ? text : @"Ảnh đính kèm";
    if ([chat[@"title"] isEqualToString:@"Trò chuyện mới"]) {
        chat[@"title"] = titleSeed.length > 30 ? [[titleSeed substringToIndex:30] stringByAppendingString:@"..."] : titleSeed;
    }

    self.promptView.text = @"";
    self.placeholderLbl.hidden = NO;
    self.pendingImage = nil;
    self.pendingImageName = nil;
    self.attachmentThumbView.image = nil;
    self.sending = YES;
    self.sendPillBtn.enabled = NO;
    [ChatStore saveChats:self.chats];
    [self layoutAll];
    [self refreshChatContent];

    __weak typeof(self) weakSelf = self;
    [GeminiClientAPI sendMessages:msgs
                           apiKey:key
                            model:[ChatStore modelName]
                     instructions:[ChatStore chatInstructions]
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
    BOOL hasImg = ([m[@"imageName"] length] > 0);
    CGFloat imgH = hasImg ? 156.0 : 0.0;
    CGFloat maxW = CGRectGetWidth(tableView.bounds) * 0.78 - 24.0;
    CGFloat textH = 0.0;
    if (text.length > 0) {
        CGRect rect = [text boundingRectWithSize:CGSizeMake(maxW, CGFLOAT_MAX)
                                        options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                     attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                        context:nil];
        textH = ceil(rect.size.height) + 14.0;
    }
    return MAX(46.0, imgH + textH + 14.0);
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

    static NSString *cid = @"ChatMsgCellV5";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cid];
    UIView *bubbleBox = nil;
    UIImageView *imgView = nil;
    UILabel *txtLbl = nil;

    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cid];
        cell.backgroundColor = [UIColor clearColor];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;

        bubbleBox = [[UIView alloc] initWithFrame:CGRectZero];
        bubbleBox.tag = 9901;
        bubbleBox.layer.cornerRadius = 15.0;
        bubbleBox.layer.masksToBounds = YES;
        [cell.contentView addSubview:bubbleBox];

        imgView = [[UIImageView alloc] initWithFrame:CGRectZero];
        imgView.tag = 9902;
        imgView.contentMode = UIViewContentModeScaleAspectFill;
        imgView.layer.cornerRadius = 11.0;
        imgView.clipsToBounds = YES;
        [bubbleBox addSubview:imgView];

        txtLbl = [[UILabel alloc] initWithFrame:CGRectZero];
        txtLbl.tag = 9903;
        txtLbl.numberOfLines = 0;
        txtLbl.font = [UIFont systemFontOfSize:15];
        txtLbl.textColor = [UIColor whiteColor];
        [bubbleBox addSubview:txtLbl];
    } else {
        bubbleBox = [cell.contentView viewWithTag:9901];
        imgView = [bubbleBox viewWithTag:9902];
        txtLbl = [bubbleBox viewWithTag:9903];
    }

    NSArray *msgs = [self currentChat][@"messages"];
    NSDictionary *m = msgs[indexPath.row];
    BOOL isUser = [m[@"role"] isEqualToString:@"user"];
    NSString *text = m[@"text"] ?: @"";
    NSString *imgName = m[@"imageName"] ?: @"";
    NSData *imgData = imgName.length > 0 ? [ChatStore loadImageDataForName:imgName] : nil;
    UIImage *msgImg = imgData ? [UIImage imageWithData:imgData] : nil;

    CGFloat rowW = CGRectGetWidth(tableView.bounds);
    CGFloat maxBubbleW = rowW * 0.78;
    CGFloat innerW = maxBubbleW - 20.0;

    CGFloat curY = 8.0;
    CGFloat boxW = 44.0;
    if (msgImg) {
        imgView.hidden = NO;
        imgView.image = msgImg;
        CGFloat iw = MIN(180.0, innerW);
        CGFloat ih = 140.0;
        imgView.frame = CGRectMake(10.0, curY, iw, ih);
        curY += ih + 8.0;
        boxW = MAX(boxW, iw + 20.0);
    } else {
        imgView.hidden = YES;
        imgView.image = nil;
    }

    if (text.length > 0) {
        txtLbl.hidden = NO;
        txtLbl.text = text;
        CGSize sz = [text boundingRectWithSize:CGSizeMake(innerW, CGFLOAT_MAX)
                                      options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                   attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                      context:nil].size;
        CGFloat tw = MIN(innerW, MAX(24.0, ceil(sz.width)));
        CGFloat th = ceil(sz.height);
        txtLbl.frame = CGRectMake(10.0, curY, tw, th);
        curY += th + 8.0;
        boxW = MAX(boxW, tw + 20.0);
    } else {
        txtLbl.hidden = YES;
        txtLbl.text = @"";
    }

    CGFloat bx = isUser ? (rowW - boxW - 14.0) : 14.0;
    bubbleBox.frame = CGRectMake(bx, 4.0, boxW, MAX(34.0, curY));
    bubbleBox.backgroundColor = isUser ? [UIColor colorWithRed:0.18 green:0.78 blue:0.48 alpha:1.0]
                                     : [UIColor colorWithRed:0.08 green:0.22 blue:0.20 alpha:0.95];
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
