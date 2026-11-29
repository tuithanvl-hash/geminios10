#import "ChatViewController.h"
#import "ChatStore.h"
#import "GeminiClientAPI.h"
#import "SettingsViewController.h"
#import "HistoryViewController.h"

@interface ChatViewController () <UITableViewDataSource, UITableViewDelegate, UITextViewDelegate, SettingsViewControllerDelegate, HistoryViewControllerDelegate>

@property (nonatomic, strong) NSMutableArray *chats;
@property (nonatomic, copy) NSString *activeChatId;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIView *emptyView;
@property (nonatomic, strong) UIView *inputBar;
@property (nonatomic, strong) UITextView *inputTextView;
@property (nonatomic, strong) UILabel *placeholderLabel;
@property (nonatomic, strong) UIButton *sendButton;
@property (nonatomic, assign) BOOL sending;
@property (nonatomic, assign) CGFloat keyboardOverlap;

@end

@implementation ChatViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.keyboardOverlap = 0.0;

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Lịch sử"
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:self
                                                                            action:@selector(openHistory)];

    UIBarButtonItem *newItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCompose
                                                                             target:self
                                                                             action:@selector(newChat)];
    UIBarButtonItem *cfgItem = [[UIBarButtonItem alloc] initWithTitle:@"API Key"
                                                                            style:UIBarButtonItemStylePlain
                                                                           target:self
                                                                           action:@selector(openSettings)];
    self.navigationItem.rightBarButtonItems = @[newItem, cfgItem];

    self.chats = [ChatStore loadChats];
    self.activeChatId = [ChatStore activeChatId];
    [self ensureActiveChat];
    [self updateTitleBar];

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = [UIColor whiteColor];
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    [self.view addSubview:self.tableView];

    [self setupEmptyView];
    [self setupInputBar];
    [self layoutSubviewsForKeyboard];
    [self updateEmptyState];
    [self scrollToBottom];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillChange:) name:UIKeyboardWillChangeFrameNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)setupEmptyView {
    self.emptyView = [[UIView alloc] initWithFrame:CGRectZero];
    self.emptyView.backgroundColor = [UIColor whiteColor];

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(24, 0, 280, 28)];
    titleLbl.text = @"Gemini Client";
    titleLbl.font = [UIFont boldSystemFontOfSize:22];
    titleLbl.textAlignment = NSTextAlignmentCenter;
    titleLbl.textColor = [UIColor blackColor];
    titleLbl.tag = 201;
    [self.emptyView addSubview:titleLbl];

    UILabel *subLbl = [[UILabel alloc] initWithFrame:CGRectMake(24, 34, 280, 44)];
    subLbl.text = @"Dán API Key và nhập tin nhắn để bắt đầu trò chuyện trực tiếp.";
    subLbl.font = [UIFont systemFontOfSize:14];
    subLbl.textAlignment = NSTextAlignmentCenter;
    subLbl.numberOfLines = 2;
    subLbl.textColor = [UIColor colorWithWhite:0.48 alpha:1.0];
    subLbl.tag = 202;
    [self.emptyView addSubview:subLbl];

    UIButton *cfgBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    cfgBtn.frame = CGRectMake(74, 88, 180, 36);
    cfgBtn.tag = 203;
    [cfgBtn setTitle:@"Cấu hình API Key" forState:UIControlStateNormal];
    cfgBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    [cfgBtn addTarget:self action:@selector(openSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.emptyView addSubview:cfgBtn];

    [self.view addSubview:self.emptyView];
}

- (void)setupInputBar {
    self.inputBar = [[UIView alloc] initWithFrame:CGRectZero];
    self.inputBar.backgroundColor = [UIColor colorWithRed:0.97 green:0.97 blue:0.97 alpha:1.0];

    UIView *topLine = [[UIView alloc] initWithFrame:CGRectZero];
    topLine.backgroundColor = [UIColor colorWithWhite:0.78 alpha:1.0];
    topLine.tag = 301;
    [self.inputBar addSubview:topLine];

    self.inputTextView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.inputTextView.font = [UIFont systemFontOfSize:16];
    self.inputTextView.delegate = self;
    self.inputTextView.backgroundColor = [UIColor whiteColor];
    self.inputTextView.layer.cornerRadius = 17.0;
    self.inputTextView.layer.borderWidth = 0.5;
    self.inputTextView.layer.borderColor = [UIColor colorWithWhite:0.78 alpha:1.0].CGColor;
    self.inputTextView.textContainerInset = UIEdgeInsetsMake(8, 8, 8, 8);
    [self.inputBar addSubview:self.inputTextView];

    self.placeholderLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.placeholderLabel.text = @"Nhập tin nhắn...";
    self.placeholderLabel.font = [UIFont systemFontOfSize:16];
    self.placeholderLabel.textColor = [UIColor colorWithWhite:0.62 alpha:1.0];
    self.placeholderLabel.userInteractionEnabled = NO;
    [self.inputTextView addSubview:self.placeholderLabel];

    self.sendButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.sendButton setTitle:@"Gửi" forState:UIControlStateNormal];
    self.sendButton.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [self.sendButton addTarget:self action:@selector(sendTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.inputBar addSubview:self.sendButton];

    [self.view addSubview:self.inputBar];
}

- (CGFloat)currentInputBarHeight {
    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat sendW = 62.0;
    CGFloat textW = MAX(80.0, w - sendW - 24.0);
    CGSize fit = [self.inputTextView sizeThatFits:CGSizeMake(textW, 96.0)];
    CGFloat innerH = MIN(96.0, MAX(36.0, ceil(fit.height)));
    return innerH + 16.0;
}

- (void)layoutSubviewsForKeyboard {
    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);
    CGFloat barH = [self currentInputBarHeight];
    CGFloat bottomY = h - self.keyboardOverlap;
    CGFloat barY = bottomY - barH;

    self.inputBar.frame = CGRectMake(0, barY, w, barH);
    UIView *topLine = [self.inputBar viewWithTag:301];
    topLine.frame = CGRectMake(0, 0, w, 0.5);

    CGFloat sendW = 62.0;
    CGFloat textW = MAX(80.0, w - sendW - 24.0);
    CGFloat innerH = barH - 16.0;
    self.inputTextView.frame = CGRectMake(10, 8, textW, innerH);
    self.placeholderLabel.frame = CGRectMake(13, 8, textW - 20, 20);
    self.sendButton.frame = CGRectMake(w - sendW - 8, barH - 8 - 36, sendW, 36);

    self.tableView.frame = CGRectMake(0, 0, w, MAX(0.0, barY));

    CGFloat emptyW = MIN(328.0, w);
    CGFloat emptyH = 140.0;
    self.emptyView.frame = CGRectMake((w - emptyW) * 0.5, MAX(12.0, (barY - emptyH) * 0.42), emptyW, emptyH);
    [self.emptyView viewWithTag:201].frame = CGRectMake(14, 0, emptyW - 28, 28);
    [self.emptyView viewWithTag:202].frame = CGRectMake(14, 34, emptyW - 28, 44);
    [self.emptyView viewWithTag:203].frame = CGRectMake((emptyW - 180) * 0.5, 88, 180, 36);
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layoutSubviewsForKeyboard];
}

- (void)updateEmptyState {
    NSArray *msgs = [self currentChat][@"messages"];
    BOOL hasMsgs = (msgs.count > 0);
    self.emptyView.hidden = hasMsgs;
    self.tableView.hidden = !hasMsgs;
    self.placeholderLabel.hidden = (self.inputTextView.text.length > 0);
}

- (void)showMissingKeyAlert {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Chưa có API Key"
                                                            message:@"Hãy bấm Cài đặt để dán Gemini API Key (app chạy trực tiếp, không mở Safari)."
                                                     preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cài đặt" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self openSettings];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Để sau" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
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
        if ([c[@"id"] isEqualToString:self.activeChatId]) {
            return c;
        }
    }
    return self.chats.firstObject;
}

- (void)updateTitleBar {
    NSMutableDictionary *c = [self currentChat];
    self.title = c[@"title"] ?: @"Gemini Client";
}

- (void)newChat {
    NSMutableDictionary *c = [ChatStore createNewChat];
    [self.chats insertObject:c atIndex:0];
    self.activeChatId = c[@"id"];
    [ChatStore setActiveChatId:self.activeChatId];
    [ChatStore saveChats:self.chats];
    [self updateTitleBar];
    [self.tableView reloadData];
    [self updateEmptyState];
}

- (void)openSettings {
    SettingsViewController *svc = [[SettingsViewController alloc] init];
    svc.delegate = self;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:svc];
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)openHistory {
    HistoryViewController *hvc = [[HistoryViewController alloc] initWithStyle:UITableViewStylePlain];
    hvc.delegate = self;
    hvc.chats = self.chats;
    hvc.activeChatId = self.activeChatId;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:hvc];
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)settingsDidSave:(SettingsViewController *)vc {
    [self updateTitleBar];
}

- (void)historyVC:(HistoryViewController *)vc didSelectChatId:(NSString *)chatId {
    if (chatId.length > 0) {
        self.activeChatId = chatId;
        [ChatStore setActiveChatId:self.activeChatId];
        [self updateTitleBar];
        [self.tableView reloadData];
        [self updateEmptyState];
        [self scrollToBottom];
    }
}

- (void)historyVCDidClearAll:(HistoryViewController *)vc {
    self.activeChatId = nil;
    [self ensureActiveChat];
    [self updateTitleBar];
    [self.tableView reloadData];
    [self updateEmptyState];
}

- (void)textViewDidChange:(UITextView *)textView {
    self.placeholderLabel.hidden = (textView.text.length > 0);
    [UIView animateWithDuration:0.12 animations:^{
        [self layoutSubviewsForKeyboard];
    }];
}

- (void)sendTapped {
    if (self.sending) return;
    NSString *text = [self.inputTextView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (text.length == 0) return;

    NSString *apiKey = [ChatStore apiKey];
    if (apiKey.length == 0) {
        [self showMissingKeyAlert];
        return;
    }

    NSMutableDictionary *chat = [self currentChat];
    NSMutableArray *msgs = chat[@"messages"];
    [msgs addObject:@{ @"role": @"user", @"text": text }];
    if ([chat[@"title"] isEqualToString:@"Trò chuyện mới"]) {
        chat[@"title"] = text.length > 28 ? [[text substringToIndex:28] stringByAppendingString:@"..."] : text;
    }

    self.inputTextView.text = @"";
    self.placeholderLabel.hidden = NO;
    self.sending = YES;
    self.sendButton.enabled = NO;
    [ChatStore saveChats:self.chats];
    [self updateTitleBar];
    [self layoutSubviewsForKeyboard];
    [self.tableView reloadData];
    [self updateEmptyState];
    [self scrollToBottom];

    __weak typeof(self) weakSelf = self;
    [GeminiClientAPI sendMessages:msgs
                           apiKey:apiKey
                            model:[ChatStore modelName]
                       completion:^(NSString * _Nullable reply, NSError * _Nullable error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        strongSelf.sending = NO;
        strongSelf.sendButton.enabled = YES;

        NSString *outText = error ? [NSString stringWithFormat:@"Lỗi: %@", error.localizedDescription] : (reply ?: @"");
        [msgs addObject:@{ @"role": @"assistant", @"text": outText }];
        [ChatStore saveChats:strongSelf.chats];
        [strongSelf.tableView reloadData];
        [strongSelf updateEmptyState];
        [strongSelf scrollToBottom];
    }];
}

- (void)scrollToBottom {
    NSArray *msgs = [self currentChat][@"messages"];
    if (msgs.count > 0 && !self.tableView.hidden) {
        NSIndexPath *idx = [NSIndexPath indexPathForRow:msgs.count - 1 inSection:0];
        [self.tableView scrollToRowAtIndexPath:idx atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }
}

- (void)keyboardWillChange:(NSNotification *)note {
    CGRect endFrame = [note.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGRect localFrame = [self.view convertRect:endFrame fromView:nil];
    self.keyboardOverlap = MAX(0.0, CGRectGetMaxY(self.view.bounds) - CGRectGetMinY(localFrame));
    NSTimeInterval dur = [note.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    [UIView animateWithDuration:(dur > 0 ? dur : 0.25) animations:^{
        [self layoutSubviewsForKeyboard];
    }];
}

#pragma mark - TableView

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSArray *msgs = [self currentChat][@"messages"];
    return msgs.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSArray *msgs = [self currentChat][@"messages"];
    NSDictionary *m = msgs[indexPath.row];
    NSString *text = m[@"text"] ?: @"";
    CGFloat maxBubbleW = CGRectGetWidth(tableView.bounds) * 0.75;
    CGRect rect = [text boundingRectWithSize:CGSizeMake(maxBubbleW - 24.0, CGFLOAT_MAX)
                                    options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                 attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                    context:nil];
    return MAX(46.0, ceil(rect.size.height) + 24.0);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"MsgCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    UILabel *bubble = nil;
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellId];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor whiteColor];
        bubble = [[UILabel alloc] initWithFrame:CGRectZero];
        bubble.tag = 9001;
        bubble.numberOfLines = 0;
        bubble.font = [UIFont systemFontOfSize:15];
        bubble.layer.cornerRadius = 15.0;
        bubble.layer.masksToBounds = YES;
        [cell.contentView addSubview:bubble];
    } else {
        bubble = [cell.contentView viewWithTag:9001];
    }

    NSArray *msgs = [self currentChat][@"messages"];
    NSDictionary *m = msgs[indexPath.row];
    BOOL isUser = [m[@"role"] isEqualToString:@"user"];
    NSString *text = m[@"text"] ?: @"";

    CGFloat rowW = CGRectGetWidth(tableView.bounds);
    CGFloat maxBubbleW = rowW * 0.75;
    CGSize textSize = [text boundingRectWithSize:CGSizeMake(maxBubbleW - 24.0, CGFLOAT_MAX)
                                       options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                    attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                       context:nil].size;

    CGFloat bw = MIN(maxBubbleW, MAX(44.0, ceil(textSize.width) + 24.0));
    CGFloat bh = ceil(textSize.height) + 16.0;
    CGFloat bx = isUser ? (rowW - bw - 12.0) : 12.0;
    bubble.frame = CGRectMake(bx, 4.0, bw, bh);
    bubble.text = text;
    bubble.backgroundColor = isUser ? [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0] : [UIColor colorWithWhite:0.90 alpha:1.0];
    bubble.textColor = isUser ? [UIColor whiteColor] : [UIColor blackColor];

    return cell;
}

@end
