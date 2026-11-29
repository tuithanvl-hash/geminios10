#import "ModelPickerViewController.h"
#import "ChatStore.h"

@interface ModelPickerViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) NSArray<NSDictionary *> *models;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UILabel *instValueLabel;
@end

@implementation ModelPickerViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.models = @[
        @{
            @"id": @"gemini-flash-lite-latest",
            @"title": @"Gemini Flash-Lite Latest",
            @"badge": @"Light & fast",
            @"sub": @"gemini-flash-lite-latest",
            @"isLite": @YES
        },
        @{
            @"id": @"gemini-flash-latest",
            @"title": @"Gemini Flash Latest",
            @"badge": @"Balanced",
            @"sub": @"gemini-flash-latest",
            @"isLite": @NO
        },
        @{
            @"id": @"gemini-3.8-flash",
            @"title": @"Gemini 3.8 Flash",
            @"badge": @"Balanced",
            @"sub": @"gemini-3.8-flash",
            @"isLite": @NO
        },
        @{
            @"id": @"gemini-3.7-flash",
            @"title": @"Gemini 3.7 Flash",
            @"badge": @"Balanced",
            @"sub": @"gemini-3.7-flash",
            @"isLite": @NO
        },
        @{
            @"id": @"gemini-3.6-flash",
            @"title": @"Gemini 3.6 Flash",
            @"badge": @"Balanced",
            @"sub": @"gemini-3.6-flash",
            @"isLite": @NO
        },
        @{
            @"id": @"gemini-3.5-flash-lite",
            @"title": @"Gemini 3.5 Flash Lite",
            @"badge": @"Light & fast",
            @"sub": @"gemini-3.5-flash-lite",
            @"isLite": @YES
        }
    ];

    if (self.sheetMode) {
        [self buildCardSheetUI];
    } else {
        [self buildFullInstructionsUI];
    }
}

- (void)buildCardSheetUI {
    self.view.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.65];
    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);

    CGFloat cardW = MIN(372.0, w - 28.0);
    CGFloat cardH = MIN(650.0, h - 140.0);
    CGFloat cardX = (w - cardW) * 0.5;
    CGFloat cardY = (h - cardH) * 0.5 + 16.0;

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(cardX, cardY, cardW, cardH)];
    card.backgroundColor = [UIColor colorWithRed:0.05 green:0.15 blue:0.14 alpha:1.0];
    card.layer.cornerRadius = 26.0;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithRed:0.18 green:0.55 blue:0.42 alpha:0.45].CGColor;
    [self.view addSubview:card];

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(22, 22, cardW - 44, 34)];
    titleLbl.text = @"Choose a model";
    titleLbl.textColor = [UIColor whiteColor];
    titleLbl.font = [UIFont fontWithName:@"Georgia" size:27] ?: [UIFont boldSystemFontOfSize:27];
    [card addSubview:titleLbl];

    UILabel *subLbl = [[UILabel alloc] initWithFrame:CGRectMake(22, 58, cardW - 44, 22)];
    subLbl.text = @"This is a free Gemini key.";
    subLbl.textColor = [UIColor colorWithWhite:0.68 alpha:1.0];
    subLbl.font = [UIFont systemFontOfSize:15];
    [card addSubview:subLbl];

    CGFloat boxTop = 94.0;
    CGFloat btnAreaH = 74.0;
    CGFloat boxH = cardH - boxTop - btnAreaH - 12.0;

    UIView *listBox = [[UIView alloc] initWithFrame:CGRectMake(18, boxTop, cardW - 36, boxH)];
    listBox.backgroundColor = [UIColor colorWithRed:0.07 green:0.19 blue:0.17 alpha:1.0];
    listBox.layer.cornerRadius = 20.0;
    listBox.layer.borderWidth = 1.0;
    listBox.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.08].CGColor;
    listBox.clipsToBounds = YES;
    [card addSubview:listBox];

    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, listBox.frame.size.width, listBox.frame.size.height) style:UITableViewStylePlain];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.backgroundColor = [UIColor clearColor];
    self.tableView.separatorColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    [listBox addSubview:self.tableView];

    CGFloat btnY = cardH - 64.0;
    CGFloat gap = 14.0;
    CGFloat btnW = (cardW - 36.0 - gap) * 0.5;

    UIButton *moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    moreBtn.frame = CGRectMake(18, btnY, btnW, 46);
    moreBtn.backgroundColor = [UIColor colorWithRed:0.06 green:0.18 blue:0.16 alpha:1.0];
    moreBtn.layer.cornerRadius = 23.0;
    moreBtn.layer.borderWidth = 1.2;
    moreBtn.layer.borderColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:0.85].CGColor;
    [moreBtn setTitle:@"More models..." forState:UIControlStateNormal];
    [moreBtn setTitleColor:[UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0] forState:UIControlStateNormal];
    moreBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    [moreBtn addTarget:self action:@selector(openMoreInstructions) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:moreBtn];

    UIButton *doneBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    doneBtn.frame = CGRectMake(18 + btnW + gap, btnY, btnW, 46);
    doneBtn.backgroundColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
    doneBtn.layer.cornerRadius = 23.0;
    [doneBtn setTitle:@"Done" forState:UIControlStateNormal];
    [doneBtn setTitleColor:[UIColor colorWithRed:0.03 green:0.12 blue:0.09 alpha:1.0] forState:UIControlStateNormal];
    doneBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [doneBtn addTarget:self action:@selector(doneTapped) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:doneBtn];
}

- (void)buildFullInstructionsUI {
    self.view.backgroundColor = [UIColor colorWithRed:0.04 green:0.13 blue:0.12 alpha:1.0];
    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);

    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    backBtn.frame = CGRectMake(12, 26, 44, 36);
    [backBtn setTitle:@"<" forState:UIControlStateNormal];
    backBtn.titleLabel.font = [UIFont systemFontOfSize:26 weight:UIFontWeightLight];
    [backBtn setTitleColor:[UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(doneTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(60, 28, w - 120, 32)];
    titleLbl.text = @"Model & instructions";
    titleLbl.textColor = [UIColor whiteColor];
    titleLbl.font = [UIFont boldSystemFontOfSize:18];
    titleLbl.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:titleLbl];

    UIButton *resetBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    resetBtn.frame = CGRectMake(w - 54, 26, 40, 36);
    [resetBtn setTitle:@"↻" forState:UIControlStateNormal];
    resetBtn.titleLabel.font = [UIFont boldSystemFontOfSize:22];
    [resetBtn setTitleColor:[UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0] forState:UIControlStateNormal];
    [resetBtn addTarget:self action:@selector(resetModelTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:resetBtn];

    CGFloat y = 76.0;
    UIView *pillBox = [[UIView alloc] initWithFrame:CGRectMake(16, y, w - 32, 46)];
    pillBox.backgroundColor = [UIColor colorWithRed:0.09 green:0.22 blue:0.20 alpha:1.0];
    pillBox.layer.cornerRadius = 23.0;
    [self.view addSubview:pillBox];

    UILabel *pillLbl = [[UILabel alloc] initWithFrame:CGRectMake(18, 10, pillBox.frame.size.width - 36, 26)];
    pillLbl.text = @"This is a free Gemini key.";
    pillLbl.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    pillLbl.font = [UIFont systemFontOfSize:15];
    [pillBox addSubview:pillLbl];
    y += 58.0;

    UIButton *instRow = [UIButton buttonWithType:UIButtonTypeCustom];
    instRow.frame = CGRectMake(16, y, w - 32, 52);
    instRow.backgroundColor = [UIColor colorWithRed:0.07 green:0.18 blue:0.17 alpha:1.0];
    instRow.layer.cornerRadius = 14.0;
    [instRow addTarget:self action:@selector(editInstructionsTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:instRow];

    UILabel *iLeft = [[UILabel alloc] initWithFrame:CGRectMake(14, 14, 175, 24)];
    iLeft.text = @"Instructions for this chat";
    iLeft.textColor = [UIColor whiteColor];
    iLeft.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    [instRow addSubview:iLeft];

    self.instValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(192, 14, instRow.frame.size.width - 216, 24)];
    self.instValueLabel.text = [ChatStore chatInstructions];
    self.instValueLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    self.instValueLabel.font = [UIFont systemFontOfSize:14];
    self.instValueLabel.textAlignment = NSTextAlignmentRight;
    [instRow addSubview:self.instValueLabel];

    UILabel *chev = [[UILabel alloc] initWithFrame:CGRectMake(instRow.frame.size.width - 20, 14, 14, 24)];
    chev.text = @">";
    chev.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    chev.font = [UIFont systemFontOfSize:18];
    [instRow addSubview:chev];
    y += 76.0;

    UILabel *secLbl = [[UILabel alloc] initWithFrame:CGRectMake(18, y, w - 36, 20)];
    secLbl.text = @"GEMINI · WORKS WITH A FREE KEY";
    secLbl.textColor = [UIColor colorWithWhite:0.62 alpha:1.0];
    secLbl.font = [UIFont boldSystemFontOfSize:12];
    [self.view addSubview:secLbl];
    y += 28.0;

    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(16, y, w - 32, MAX(120.0, h - y - 24.0)) style:UITableViewStylePlain];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.backgroundColor = [UIColor colorWithRed:0.06 green:0.17 blue:0.16 alpha:1.0];
    self.tableView.layer.cornerRadius = 18.0;
    self.tableView.separatorColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    [self.view addSubview:self.tableView];
}

- (void)openMoreInstructions {
    ModelPickerViewController *fullVC = [[ModelPickerViewController alloc] init];
    fullVC.delegate = self.delegate;
    fullVC.sheetMode = NO;
    fullVC.modalPresentationStyle = UIModalPresentationFullScreen;
    __weak typeof(self) weakSelf = self;
    [self dismissViewControllerAnimated:NO completion:^{
        UIViewController *top = [UIApplication sharedApplication].keyWindow.rootViewController;
        while (top.presentedViewController) top = top.presentedViewController;
        [top presentViewController:fullVC animated:YES completion:nil];
        (void)weakSelf;
    }];
}

- (void)resetModelTapped {
    [ChatStore setModelName:@"gemini-flash-lite-latest"];
    [self.tableView reloadData];
}

- (void)editInstructionsTapped {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Instructions for this chat"
                                                               message:@"Nhập hướng dẫn hệ thống cho cuộc trò chuyện"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.text = [ChatStore chatInstructions];
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Lưu" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *val = ac.textFields.firstObject.text ?: @"";
        [ChatStore setChatInstructions:val];
        self.instValueLabel.text = [ChatStore chatInstructions];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)doneTapped {
    if ([self.delegate respondsToSelector:@selector(modelPickerDidFinish:)]) {
        [self.delegate modelPickerDidFinish:self];
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.models.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.sheetMode ? 84.0 : 88.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *mid = @"ModelRow";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:mid];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:mid];
        cell.backgroundColor = [UIColor clearColor];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    for (UIView *sub in cell.contentView.subviews) [sub removeFromSuperview];

    NSDictionary *item = self.models[indexPath.row];
    BOOL selected = [[ChatStore modelName] isEqualToString:item[@"id"]];
    BOOL isLite = [item[@"isLite"] boolValue];

    UIView *sparkCircle = [[UIView alloc] initWithFrame:CGRectMake(14, 18, 44, 44)];
    sparkCircle.backgroundColor = [UIColor colorWithRed:0.11 green:0.25 blue:0.22 alpha:1.0];
    sparkCircle.layer.cornerRadius = 22.0;
    sparkCircle.layer.borderWidth = selected ? 2.0 : 0.0;
    sparkCircle.layer.borderColor = selected ? [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0].CGColor : [UIColor clearColor].CGColor;
    [cell.contentView addSubview:sparkCircle];

    UILabel *starLbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 44, 44)];
    starLbl.text = @"✦";
    starLbl.textAlignment = NSTextAlignmentCenter;
    starLbl.font = [UIFont boldSystemFontOfSize:20];
    starLbl.textColor = selected ? [UIColor colorWithRed:0.65 green:0.50 blue:0.95 alpha:1.0]
                                 : [UIColor colorWithRed:0.55 green:0.42 blue:0.85 alpha:0.9];
    [sparkCircle addSubview:starLbl];

    CGFloat w = CGRectGetWidth(tableView.bounds);
    UILabel *tLbl = [[UILabel alloc] initWithFrame:CGRectMake(68, 13, w - 110, 24)];
    tLbl.text = item[@"title"];
    tLbl.textColor = [UIColor whiteColor];
    tLbl.font = [UIFont boldSystemFontOfSize:17];
    [cell.contentView addSubview:tLbl];

    NSString *badgeStr = item[@"badge"];
    CGFloat badgeW = [badgeStr sizeWithAttributes:@{NSFontAttributeName: [UIFont boldSystemFontOfSize:12]}].width + 18.0;
    UILabel *badgeLbl = [[UILabel alloc] initWithFrame:CGRectMake(68, 43, badgeW, 22)];
    badgeLbl.text = badgeStr;
    badgeLbl.textAlignment = NSTextAlignmentCenter;
    badgeLbl.font = [UIFont boldSystemFontOfSize:12];
    badgeLbl.layer.cornerRadius = 11.0;
    badgeLbl.layer.masksToBounds = YES;
    if (isLite) {
        badgeLbl.backgroundColor = [UIColor colorWithRed:0.08 green:0.28 blue:0.22 alpha:1.0];
        badgeLbl.textColor = [UIColor colorWithRed:0.28 green:0.88 blue:0.62 alpha:1.0];
    } else {
        badgeLbl.backgroundColor = [UIColor colorWithRed:0.08 green:0.27 blue:0.20 alpha:1.0];
        badgeLbl.textColor = [UIColor colorWithRed:0.32 green:0.86 blue:0.56 alpha:1.0];
    }
    [cell.contentView addSubview:badgeLbl];

    UILabel *subLbl = [[UILabel alloc] initWithFrame:CGRectMake(68 + badgeW + 8, 43, w - (68 + badgeW + 46), 22)];
    subLbl.text = item[@"sub"];
    subLbl.textColor = [UIColor colorWithWhite:0.62 alpha:1.0];
    subLbl.font = [UIFont systemFontOfSize:13];
    subLbl.lineBreakMode = NSLineBreakByTruncatingMiddle;
    [cell.contentView addSubview:subLbl];

    if (selected) {
        UILabel *chk = [[UILabel alloc] initWithFrame:CGRectMake(w - 42, 26, 26, 26)];
        chk.text = @"✓";
        chk.textAlignment = NSTextAlignmentCenter;
        chk.font = [UIFont boldSystemFontOfSize:15];
        chk.textColor = [UIColor colorWithRed:0.04 green:0.15 blue:0.11 alpha:1.0];
        chk.backgroundColor = [UIColor colorWithRed:0.20 green:0.84 blue:0.55 alpha:1.0];
        chk.layer.cornerRadius = 13.0;
        chk.layer.masksToBounds = YES;
        [cell.contentView addSubview:chk];
    }

    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *item = self.models[indexPath.row];
    [ChatStore setModelName:item[@"id"]];
    [self.tableView reloadData];
    if ([self.delegate respondsToSelector:@selector(modelPickerDidFinish:)]) {
        [self.delegate modelPickerDidFinish:self];
    }
}

@end
