#import "SettingsViewController.h"
#import "ChatStore.h"
#import "AppearanceViewController.h"
#import "ModelPickerViewController.h"

@interface SettingsViewController () <AppearanceViewControllerDelegate, ModelPickerViewControllerDelegate>
@property (nonatomic, strong) UITextField *apiKeyField;
@property (nonatomic, strong) UILabel *modelValueLbl;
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

    UIButton *appBtn = [self makeRowBtnFrame:CGRectMake(16, y, w - 32, 54) title:@"Appearance" subtitle:[ChatStore themeMode] action:@selector(openAppearance)];
    [self.view addSubview:appBtn];
    y += 66.0;

    UIButton *modelRow = [self makeRowBtnFrame:CGRectMake(16, y, w - 32, 54) title:@"Model & instructions" subtitle:[ChatStore modelName] action:@selector(openModelPicker)];
    self.modelValueLbl = [modelRow viewWithTag:802];
    [self.view addSubview:modelRow];
    y += 72.0;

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
    y += 48.0;

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.frame = CGRectMake(16, y, 150, 32);
    [pasteBtn setTitle:@"Dán Clipboard" forState:UIControlStateNormal];
    [pasteBtn setTitleColor:[UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0] forState:UIControlStateNormal];
    [pasteBtn addTarget:self action:@selector(pasteTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:pasteBtn];
    y += 38.0;

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 36)];
    self.statusLabel.text = @"Hỗ trợ gửi ảnh, chọn model Gemini & hướng dẫn trực tiếp.";
    self.statusLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    self.statusLabel.font = [UIFont systemFontOfSize:13];
    self.statusLabel.numberOfLines = 2;
    [self.view addSubview:self.statusLabel];
}

- (UIButton *)makeRowBtnFrame:(CGRect)frame title:(NSString *)title subtitle:(NSString *)sub action:(SEL)sel {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = frame;
    btn.backgroundColor = [UIColor colorWithRed:0.09 green:0.20 blue:0.19 alpha:1.0];
    btn.layer.cornerRadius = 14.0;
    [btn addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];

    UILabel *tLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, frame.size.width * 0.52, 30)];
    tLbl.text = title;
    tLbl.textColor = [UIColor whiteColor];
    tLbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    [btn addSubview:tLbl];

    UILabel *sLbl = [[UILabel alloc] initWithFrame:CGRectMake(frame.size.width * 0.50, 12, frame.size.width * 0.42, 30)];
    sLbl.text = sub;
    sLbl.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    sLbl.font = [UIFont systemFontOfSize:13];
    sLbl.textAlignment = NSTextAlignmentRight;
    sLbl.tag = 802;
    [btn addSubview:sLbl];

    UILabel *chev = [[UILabel alloc] initWithFrame:CGRectMake(frame.size.width - 26, 12, 16, 30)];
    chev.text = @">";
    chev.textColor = [UIColor whiteColor];
    chev.font = [UIFont systemFontOfSize:18];
    [btn addSubview:chev];

    return btn;
}

- (void)openAppearance {
    AppearanceViewController *avc = [[AppearanceViewController alloc] init];
    avc.delegate = self;
    [self presentViewController:avc animated:YES completion:nil];
}

- (void)openModelPicker {
    ModelPickerViewController *mvc = [[ModelPickerViewController alloc] init];
    mvc.delegate = self;
    mvc.sheetMode = NO;
    mvc.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:mvc animated:YES completion:nil];
}

- (void)modelPickerDidFinish:(ModelPickerViewController *)vc {
    self.modelValueLbl.text = [ChatStore modelName];
    if ([self.delegate respondsToSelector:@selector(settingsDidSave:)]) {
        [self.delegate settingsDidSave:self];
    }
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
    if ([self.delegate respondsToSelector:@selector(settingsDidSave:)]) {
        [self.delegate settingsDidSave:self];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
