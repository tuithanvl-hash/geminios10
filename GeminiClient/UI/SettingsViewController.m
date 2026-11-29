#import "SettingsViewController.h"
#import "ChatStore.h"

@interface SettingsViewController ()
@property (nonatomic, strong) UITextField *apiKeyField;
@property (nonatomic, strong) UISegmentedControl *modelSegment;
@property (nonatomic, strong) UILabel *statusLabel;
@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Cài đặt API Key";
    self.view.backgroundColor = [UIColor colorWithRed:0.94 green:0.94 blue:0.96 alpha:1.0];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                                                          target:self
                                                                                          action:@selector(cancelTapped)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave
                                                                                           target:self
                                                                                           action:@selector(saveTapped)];

    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat y = 20.0;

    UILabel *keyTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 20)];
    keyTitle.text = @"Gemini API Key";
    keyTitle.font = [UIFont boldSystemFontOfSize:13];
    keyTitle.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    [self.view addSubview:keyTitle];
    y += 24;

    self.apiKeyField = [[UITextField alloc] initWithFrame:CGRectMake(16, y, w - 32, 42)];
    self.apiKeyField.backgroundColor = [UIColor whiteColor];
    self.apiKeyField.placeholder = @"Dán API Key (AIza...) vào đây";
    self.apiKeyField.text = [ChatStore apiKey];
    self.apiKeyField.font = [UIFont systemFontOfSize:15];
    self.apiKeyField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.apiKeyField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.apiKeyField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.apiKeyField.layer.borderColor = [UIColor colorWithWhite:0.80 alpha:1.0].CGColor;
    self.apiKeyField.layer.borderWidth = 0.5;
    self.apiKeyField.layer.cornerRadius = 8.0;
    UIView *pad = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 42)];
    self.apiKeyField.leftView = pad;
    self.apiKeyField.leftViewMode = UITextFieldViewModeAlways;
    [self.view addSubview:self.apiKeyField];
    y += 50;

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.frame = CGRectMake(16, y, 160, 36);
    pasteBtn.backgroundColor = [UIColor whiteColor];
    pasteBtn.layer.cornerRadius = 8.0;
    pasteBtn.layer.borderWidth = 0.5;
    pasteBtn.layer.borderColor = [UIColor colorWithWhite:0.80 alpha:1.0].CGColor;
    [pasteBtn setTitle:@"Dán từ Clipboard" forState:UIControlStateNormal];
    [pasteBtn addTarget:self action:@selector(pasteFromClipboard) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:pasteBtn];

    UIButton *clearBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    clearBtn.frame = CGRectMake(188, y, 110, 36);
    [clearBtn setTitleColor:[UIColor colorWithRed:1.0 green:0.23 blue:0.19 alpha:1.0] forState:UIControlStateNormal];
    [clearBtn setTitle:@"Xóa Key" forState:UIControlStateNormal];
    [clearBtn addTarget:self action:@selector(clearKeyTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:clearBtn];
    y += 52;

    UILabel *modelTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 20)];
    modelTitle.text = @"Mô hình Gemini";
    modelTitle.font = [UIFont boldSystemFontOfSize:13];
    modelTitle.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    [self.view addSubview:modelTitle];
    y += 24;

    NSArray *models = @[@"gemini-2.5-flash", @"gemini-2.5-flash-lite", @"gemini-3-flash-preview"];
    self.modelSegment = [[UISegmentedControl alloc] initWithItems:models];
    self.modelSegment.frame = CGRectMake(16, y, w - 32, 32);
    NSString *curModel = [ChatStore modelName];
    NSInteger idx = [models indexOfObject:curModel];
    self.modelSegment.selectedSegmentIndex = (idx != NSNotFound) ? idx : 0;
    [self.view addSubview:self.modelSegment];
    y += 44;

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, y, w - 32, 48)];
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.font = [UIFont systemFontOfSize:13];
    self.statusLabel.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    self.statusLabel.text = @"Kết nối trực tiếp qua NSURLSession trên máy iOS, không mở Safari.";
    [self.view addSubview:self.statusLabel];
}

- (void)pasteFromClipboard {
    NSString *clip = [UIPasteboard generalPasteboard].string;
    if (clip.length > 0) {
        self.apiKeyField.text = [clip stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        self.statusLabel.text = @"Đã dán Key từ clipboard. Bấm Lưu để áp dụng.";
    } else {
        self.statusLabel.text = @"Clipboard hiện đang trống.";
    }
}

- (void)clearKeyTapped {
    self.apiKeyField.text = @"";
    self.statusLabel.text = @"Đã xóa nội dung ô Key. Bấm Lưu để cập nhật.";
}

- (void)cancelTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)saveTapped {
    [ChatStore setApiKey:self.apiKeyField.text];
    NSArray *models = @[@"gemini-2.5-flash", @"gemini-2.5-flash-lite", @"gemini-3-flash-preview"];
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
