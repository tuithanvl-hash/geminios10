#import "AppearanceViewController.h"
#import "ChatStore.h"

@interface AppearanceViewController ()
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIView *lightCard;
@property (nonatomic, strong) UIView *darkCard;
@property (nonatomic, strong) UILabel *lightCheck;
@property (nonatomic, strong) UILabel *darkCheck;
@property (nonatomic, strong) UISwitch *autoSwitch;
@property (nonatomic, strong) UIButton *iconRowBtn;
@property (nonatomic, strong) UIButton *themeRowBtn;
@property (nonatomic, strong) UIButton *accentRowBtn;
@end

@implementation AppearanceViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.04 green:0.12 blue:0.11 alpha:1.0];

    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);

    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    backBtn.frame = CGRectMake(12, 24, 44, 36);
    [backBtn setTitle:@"<" forState:UIControlStateNormal];
    backBtn.titleLabel.font = [UIFont systemFontOfSize:26 weight:UIFontWeightLight];
    [backBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(60, 26, w - 120, 32)];
    titleLbl.text = @"Appearance";
    titleLbl.textColor = [UIColor whiteColor];
    titleLbl.font = [UIFont boldSystemFontOfSize:19];
    titleLbl.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:titleLbl];

    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 66, w, h - 66)];
    [self.view addSubview:self.scrollView];

    CGFloat y = 14.0;
    UILabel *secLbl = [[UILabel alloc] initWithFrame:CGRectMake(18, y, w - 36, 22)];
    secLbl.text = @"Light or dark?";
    secLbl.textColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
    secLbl.font = [UIFont boldSystemFontOfSize:15];
    [self.scrollView addSubview:secLbl];
    y += 30.0;

    UIView *previewBox = [[UIView alloc] initWithFrame:CGRectMake(16, y, w - 32, 248)];
    previewBox.backgroundColor = [UIColor colorWithRed:0.08 green:0.18 blue:0.17 alpha:1.0];
    previewBox.layer.cornerRadius = 18.0;
    previewBox.layer.borderWidth = 1.0;
    previewBox.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.08].CGColor;
    [self.scrollView addSubview:previewBox];

    CGFloat halfW = (previewBox.frame.size.width - 48.0) * 0.5;
    self.lightCard = [self buildPhonePreviewFrame:CGRectMake(16, 16, halfW, 176) isDark:NO];
    self.darkCard = [self buildPhonePreviewFrame:CGRectMake(32 + halfW, 16, halfW, 176) isDark:YES];
    [previewBox addSubview:self.lightCard];
    [previewBox addSubview:self.darkCard];

    UITapGestureRecognizer *tapLight = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectLight)];
    [self.lightCard addGestureRecognizer:tapLight];
    UITapGestureRecognizer *tapDark = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectDark)];
    [self.darkCard addGestureRecognizer:tapDark];

    UILabel *lightLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 196, halfW, 20)];
    lightLbl.text = @"Light";
    lightLbl.textColor = [UIColor whiteColor];
    lightLbl.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    lightLbl.textAlignment = NSTextAlignmentCenter;
    [previewBox addSubview:lightLbl];

    UILabel *darkLbl = [[UILabel alloc] initWithFrame:CGRectMake(32 + halfW, 196, halfW, 20)];
    darkLbl.text = @"Dark";
    darkLbl.textColor = [UIColor whiteColor];
    darkLbl.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    darkLbl.textAlignment = NSTextAlignmentCenter;
    [previewBox addSubview:darkLbl];

    self.lightCheck = [[UILabel alloc] initWithFrame:CGRectMake(16 + (halfW - 24) * 0.5, 218, 24, 24)];
    self.lightCheck.textAlignment = NSTextAlignmentCenter;
    self.lightCheck.layer.cornerRadius = 12.0;
    self.lightCheck.layer.masksToBounds = YES;
    self.lightCheck.layer.borderWidth = 1.5;
    self.lightCheck.layer.borderColor = [UIColor colorWithWhite:0.55 alpha:1.0].CGColor;
    [previewBox addSubview:self.lightCheck];

    self.darkCheck = [[UILabel alloc] initWithFrame:CGRectMake(32 + halfW + (halfW - 24) * 0.5, 218, 24, 24)];
    self.darkCheck.textAlignment = NSTextAlignmentCenter;
    self.darkCheck.layer.cornerRadius = 12.0;
    self.darkCheck.layer.masksToBounds = YES;
    [previewBox addSubview:self.darkCheck];

    y += 262.0;

    UIView *autoBox = [[UIView alloc] initWithFrame:CGRectMake(16, y, w - 32, 56)];
    autoBox.backgroundColor = [UIColor colorWithRed:0.08 green:0.18 blue:0.17 alpha:1.0];
    autoBox.layer.cornerRadius = 16.0;
    [self.scrollView addSubview:autoBox];

    UILabel *autoLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 14, 180, 28)];
    autoLbl.text = @"Automatic";
    autoLbl.textColor = [UIColor whiteColor];
    autoLbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    [autoBox addSubview:autoLbl];

    self.autoSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(autoBox.frame.size.width - 66, 12, 51, 31)];
    self.autoSwitch.on = [ChatStore autoTheme];
    [self.autoSwitch addTarget:self action:@selector(autoChanged:) forControlEvents:UIControlEventValueChanged];
    [autoBox addSubview:self.autoSwitch];
    y += 66.0;

    UILabel *autoDesc = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 52)];
    autoDesc.text = @"Turn on Automatic and the app switches to dark from 18:00 to 06:00 by your device clock, and back to light during the day.";
    autoDesc.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    autoDesc.font = [UIFont systemFontOfSize:13];
    autoDesc.numberOfLines = 3;
    [self.scrollView addSubview:autoDesc];
    y += 62.0;

    self.iconRowBtn = [self makeRowButtonFrame:CGRectMake(16, y, w - 32, 64)
                                             title:@"App icon"
                                          subtitle:[ChatStore appIconStyle]
                                            action:@selector(cycleIconStyle)];
    [self.scrollView addSubview:self.iconRowBtn];
    y += 72.0;

    self.themeRowBtn = [self makeRowButtonFrame:CGRectMake(16, y, w - 32, 64)
                                              title:@"Chat theme"
                                           subtitle:[ChatStore chatThemeName]
                                             action:@selector(cycleChatTheme)];
    [self.scrollView addSubview:self.themeRowBtn];
    y += 72.0;

    self.accentRowBtn = [self makeRowButtonFrame:CGRectMake(16, y, w - 32, 64)
                                              title:@"Accent colour"
                                           subtitle:[ChatStore accentName]
                                             action:@selector(cycleAccent)];
    [self.scrollView addSubview:self.accentRowBtn];
    y += 88.0;

    self.scrollView.contentSize = CGSizeMake(w, y);
    [self refreshChecks];
}

- (UIView *)buildPhonePreviewFrame:(CGRect)frame isDark:(BOOL)isDark {
    UIView *v = [[UIView alloc] initWithFrame:frame];
    v.userInteractionEnabled = YES;
    v.layer.cornerRadius = 18.0;
    v.layer.masksToBounds = YES;
    v.backgroundColor = isDark ? [UIColor colorWithRed:0.05 green:0.08 blue:0.08 alpha:1.0]
                             : [UIColor colorWithRed:0.11 green:0.56 blue:0.49 alpha:1.0];

    UILabel *clock = [[UILabel alloc] initWithFrame:CGRectMake(0, 8, frame.size.width, 14)];
    clock.text = @"09:41";
    clock.textColor = [UIColor whiteColor];
    clock.font = [UIFont boldSystemFontOfSize:11];
    clock.textAlignment = NSTextAlignmentCenter;
    [v addSubview:clock];

    UIView *bubbleIn = [[UIView alloc] initWithFrame:CGRectMake(12, 34, frame.size.width - 24, 52)];
    bubbleIn.backgroundColor = isDark ? [UIColor colorWithRed:0.13 green:0.19 blue:0.18 alpha:1.0] : [UIColor whiteColor];
    bubbleIn.layer.cornerRadius = 10.0;
    [v addSubview:bubbleIn];

    UIView *bubbleOut = [[UIView alloc] initWithFrame:CGRectMake(frame.size.width * 0.42, 98, frame.size.width * 0.46, 26)];
    bubbleOut.backgroundColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
    bubbleOut.layer.cornerRadius = 10.0;
    [v addSubview:bubbleOut];

    UIView *bar = [[UIView alloc] initWithFrame:CGRectMake(10, frame.size.height - 30, frame.size.width - 20, 20)];
    bar.backgroundColor = isDark ? [UIColor colorWithRed:0.11 green:0.16 blue:0.15 alpha:1.0] : [UIColor whiteColor];
    bar.layer.cornerRadius = 10.0;
    [v addSubview:bar];

    return v;
}

- (UIButton *)makeRowButtonFrame:(CGRect)frame title:(NSString *)title subtitle:(NSString *)sub action:(SEL)sel {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = frame;
    btn.backgroundColor = [UIColor colorWithRed:0.08 green:0.18 blue:0.17 alpha:1.0];
    btn.layer.cornerRadius = 16.0;
    [btn addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];

    UILabel *tLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, frame.size.width - 54, 22)];
    tLbl.text = title;
    tLbl.textColor = [UIColor whiteColor];
    tLbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    tLbl.tag = 501;
    [btn addSubview:tLbl];

    UILabel *sLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 33, frame.size.width - 54, 20)];
    sLbl.text = sub;
    sLbl.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    sLbl.font = [UIFont systemFontOfSize:13];
    sLbl.tag = 502;
    [btn addSubview:sLbl];

    UILabel *chev = [[UILabel alloc] initWithFrame:CGRectMake(frame.size.width - 28, 20, 16, 24)];
    chev.text = @">";
    chev.textColor = [UIColor colorWithWhite:0.70 alpha:1.0];
    chev.font = [UIFont systemFontOfSize:18];
    [btn addSubview:chev];

    return btn;
}

- (void)refreshChecks {
    BOOL isDark = [[ChatStore themeMode] isEqualToString:@"dark"];
    if (isDark) {
        self.darkCheck.text = @"✓";
        self.darkCheck.textColor = [UIColor blackColor];
        self.darkCheck.backgroundColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
        self.darkCheck.layer.borderWidth = 0;

        self.lightCheck.text = @"";
        self.lightCheck.backgroundColor = [UIColor clearColor];
        self.lightCheck.layer.borderWidth = 1.5;
    } else {
        self.lightCheck.text = @"✓";
        self.lightCheck.textColor = [UIColor blackColor];
        self.lightCheck.backgroundColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
        self.lightCheck.layer.borderWidth = 0;

        self.darkCheck.text = @"";
        self.darkCheck.backgroundColor = [UIColor clearColor];
        self.darkCheck.layer.borderWidth = 1.5;
    }

    ((UILabel *)[self.iconRowBtn viewWithTag:502]).text = [ChatStore appIconStyle];
    ((UILabel *)[self.themeRowBtn viewWithTag:502]).text = [ChatStore chatThemeName];
    ((UILabel *)[self.accentRowBtn viewWithTag:502]).text = [ChatStore accentName];

    if ([self.delegate respondsToSelector:@selector(appearanceDidChange:)]) {
        [self.delegate appearanceDidChange:self];
    }
}

- (void)selectLight {
    [ChatStore setThemeMode:@"light"];
    [self refreshChecks];
}

- (void)selectDark {
    [ChatStore setThemeMode:@"dark"];
    [self refreshChecks];
}

- (void)autoChanged:(UISwitch *)sw {
    [ChatStore setAutoTheme:sw.on];
    [self refreshChecks];
}

- (void)cycleIconStyle {
    NSArray *arr = @[@"Harmony Bolt · R/Y/B", @"Default · Dark", @"Emerald · Flat"];
    NSInteger idx = ([arr indexOfObject:[ChatStore appIconStyle]] + 1) % arr.count;
    [ChatStore setAppIconStyle:arr[idx]];
    [self refreshChecks];
}

- (void)cycleChatTheme {
    NSArray *arr = @[@"Dopamine", @"Emerald Forest", @"Minimal Slate"];
    NSInteger idx = ([arr indexOfObject:[ChatStore chatThemeName]] + 1) % arr.count;
    [ChatStore setChatThemeName:arr[idx]];
    [self refreshChecks];
}

- (void)cycleAccent {
    NSArray *arr = @[@"Default", @"Emerald", @"Sky Blue"];
    NSInteger idx = ([arr indexOfObject:[ChatStore accentName]] + 1) % arr.count;
    [ChatStore setAccentName:arr[idx]];
    [self refreshChecks];
}

- (void)backTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
