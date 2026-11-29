#import "SettingsViewController.h"
#import "ChatStore.h"
#import "AppearanceViewController.h"

@interface SettingsViewController () <AppearanceViewControllerDelegate>
@property (nonatomic, strong) UITextField *apiKeyField;
@property (nonatomic, strong) UISegmentedControl *modelSegment;
@property (nonatomic, strong) UILabel *statusLabel;
@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Settings";
    self.view.backgroundColor = [UIColor colorWithRed:0.05 green:0.15 blue:0.14 alpha:1.0];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Đóng"
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:self
                                                                            action:@selector(closeTapped)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Lưu"
                                                                              style:UIBarButtonItemStyleDone
                                                                             target:self
                                                                             action:@selector(saveTapped)];

    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat y = 18.0;

    UIButton *appBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    appBtn.frame = CGRectMake(16, y, w - 32, 54);
    appBtn.backgroundColor = [UIColor colorWithRed:0.09 green:0.20 blue:0.19 alpha:1.0];
    appBtn.layer.cornerRadius = 14.0;
    [appBtn addTarget:self action:@selector(openAppearance) forControlEvents:UIControlEventTouchUpInside];

    UILabel *appLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, w - 80, 30)];
    appLbl.text = @"Appearance";
    appLbl.textColor = [UIColor whiteColor];
    appLbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    [appBtn addSubview:appLbl];

    UILabel *chev = [[UILabel alloc] initWithFrame:CGRectMake(w - 60, 12, 20, 30)];
    chev.text = @">";
    chev.textColor = [UIColor whiteColor];
    chev.font = [UIFont systemFontOfSize:18];
    [appBtn addSubview:chev];

    [self.view addSubview:appBtn];
    y += 70.0;

    UILabel *keyLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 22)];
    keyLbl.text = @"Gemini API Key";
    keyLbl.textColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
    keyLbl.font = [UIFont boldSystemFontOfSize:14];
    [self.view addSubview:keyLbl];
    y += 26.0;

    self.apiKeyField = [[UITextField alloc] initWithFrame:CGRectMake(16, y, w - 32, 42)];
    self.apiKeyField.backgroundColor = [UIColor colorWithRed:0.09 green:0.20 blue:0.19 alpha:1.0];
    self.apiKeyField.textColor = [UIColor whiteColor];
    self.apiKeyField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Dán API Key (AIza...) vào đây"
                                                                           attributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:0.55 alpha:1.0]}];
    self.apiKeyField.text = [ChatStore apiKey];
    self.apiKeyField.font = [UIFont systemFontOfSize:15];
    self.apiKeyField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.apiKeyField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.apiKeyField.layer.cornerRadius = 10.0;
    UIView *pad = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 42)];
    self.apiKeyField.leftView = pad;
    self.apiKeyField.leftViewMode = UITextFieldViewModeAlways;
    [self.view addSubview:self.apiKeyField];
    y += 50.0;

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.frame = CGRectMake(16, y, 150, 34);
    [pasteBtn setTitle:@"Dán Clipboard" forState:UIControlStateNormal];
    [pasteBtn setTitleColor:[UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0] forState:UIControlStateNormal];
    [pasteBtn addTarget:self action:@selector(pasteTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:pasteBtn];
    y += 44.0;

    UILabel *modelLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 22)];
    modelLbl.text = @"Model";
    modelLbl.textColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
    modelLbl.font = [UIFont boldSystemFontOfSize:14];
    [self.view addSubview:modelLbl];
    y += 26.0;

    NSArray *models = @[@"gemini-2.5-flash-lite", @"gemini-2.5-flash", @"gemini-3-flash-preview"];
    self.modelSegment = [[UISegmentedControl alloc] initWithItems:models];
    self.modelSegment.frame = CGRectMake(16, y, w - 32, 32);
    NSInteger idx = [models indexOfObject:[ChatStore modelName]];
    self.modelSegment.selectedSegmentIndex = (idx != NSNotFound) ? idx : 0;
    [self.view addSubview:self.modelSegment];
    y += 44.0;

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 40)];
    self.statusLabel.text = @"Chạy trực tiếp trên máy thật qua NSURLSession (không qua Safari).";
    self.statusLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    self.statusLabel.font = [UIFont systemFontOfSize:13];
    self.statusLabel.numberOfLines = 2;
    [self.view addSubview:self.statusLabel];
}

- (void)openAppearance {
    AppearanceViewController *avc = [[AppearanceViewController alloc] init];
    avc.delegate = self;
    [self presentViewController:avc animated:YES completion:nil];
}

- (void)appearanceDidChange:(AppearanceViewController *)vc {
    if ([self.delegate respondsToSelector:@selector(settingsDidSave:)]) {
        [self.delegate settingsDidSave:self];
    }
}

- (void)pasteTapped {
    NSString *s = [UIPasteboard generalPasteboard].string;
    if (s.length > 0) {
        self.apiKeyField.text = [s stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        self.statusLabel.text = @"Đã dán API Key từ clipboard. Bấm Lưu để áp dụng.";
    }
}

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)saveTapped {
    [ChatStore setApiKey:self.apiKeyField.text];
    NSArray *models = @[@"gemini-2.5-flash-lite", @"gemini-2.5-flash", @"gemini-3-flash-preview"];
    NSInteger idx = self.modelSegment.selectedSegmentIndex;
    if (idx >= 0 && idx < (NSInteger)models.count) {
        [ChatStore setModelName:models[idx]];
    }
    if ([self.delegate respondsToSelector:@selector(settingsDidSave:)]) {
        [self.delegate settingsDidSave:self];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
