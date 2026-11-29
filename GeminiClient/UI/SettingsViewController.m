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
    self.title = @"Cai dat API Key";
    self.view.backgroundColor = [UIColor colorWithRed:0.94 green:0.94 blue:0.96 alpha:1.0];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                                                          target:self
                                                                                          action:@selector(cancelTapped)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave
                                                                                           target:self
                                                                                           action:@selector(saveTapped)];

    CGFloat w = CGRectGetWidth(self.view.bounds);

    UILabel *keyTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 20, w - 32, 22)];
    keyTitle.text = @"Dan Gemini API Key (AIza...)";
    keyTitle.font = [UIFont boldSystemFontOfSize:14];
    keyTitle.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    [self.view addSubview:keyTitle];

    self.apiKeyField = [[UITextField alloc] initWithFrame:CGRectMake(16, 46, w - 32, 42)];
    self.apiKeyField.backgroundColor = [UIColor whiteColor];
    self.apiKeyField.placeholder = @"Dan API Key vao day...";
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

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.frame = CGRectMake(16, 96, 140, 34);
    [pasteBtn setTitle:@"Dan tu Clipboard" forState:UIControlStateNormal];
    [pasteBtn addTarget:self action:@selector(pasteFromClipboard) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:pasteBtn];

    UILabel *modelTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 144, w - 32, 22)];
    modelTitle.text = @"Chon Model";
    modelTitle.font = [UIFont boldSystemFontOfSize:14];
    modelTitle.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    [self.view addSubview:modelTitle];

    NSArray *models = @[@"gemini-2.5-flash", @"gemini-2.5-flash-lite", @"gemini-3-flash-preview"];
    self.modelSegment = [[UISegmentedControl alloc] initWithItems:models];
    self.modelSegment.frame = CGRectMake(16, 170, w - 32, 32);
    NSString *curModel = [ChatStore modelName];
    NSInteger idx = [models indexOfObject:curModel];
    self.modelSegment.selectedSegmentIndex = (idx != NSNotFound) ? idx : 0;
    [self.view addSubview:self.modelSegment];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 214, w - 32, 48)];
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.font = [UIFont systemFontOfSize:13];
    self.statusLabel.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    self.statusLabel.text = @"App native chay truc tiep qua NSURLSession, khong mo Safari.";
    [self.view addSubview:self.statusLabel];
}

- (void)pasteFromClipboard {
    NSString *clip = [UIPasteboard generalPasteboard].string;
    if (clip.length > 0) {
        self.apiKeyField.text = [clip stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        self.statusLabel.text = @"Da dan tu clipboard. Bam Luu de ap dung.";
    } else {
        self.statusLabel.text = @"Clipboard dang trong.";
    }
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
