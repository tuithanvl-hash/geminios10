#import "ChatViewController.h"
#import "ChatStore.h"
#import "GeminiClientAPI.h"
#import "SettingsViewController.h"
#import "HistoryViewController.h"

@interface ChatViewController () <UITableViewDataSource, UITableViewDelegate, UITextViewDelegate, SettingsViewControllerDelegate, HistoryViewControllerDelegate>

@property (nonatomic, strong) NSMutableArray *chats;
@property (nonatomic, copy) NSString *activeChatId;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIView *inputBar;
@property (nonatomic, strong) UITextView *inputTextView;
@property (nonatomic, strong) UIButton *sendButton;
@property (nonatomic, assign) BOOL sending;

@end

@implementation ChatViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Lich su"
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

    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);
    CGFloat barH = 52.0;

    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, w, h - barH) style:UITableViewStylePlain];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = [UIColor whiteColor];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.tableView];

    self.inputBar = [[UIView alloc] initWithFrame:CGRectMake(0, h - barH, w, barH)];
    self.inputBar.backgroundColor = [UIColor colorWithRed:0.97 green:0.97 blue:0.97 alpha:1.0];
    self.inputBar.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;

    UIView *topLine = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 0.5)];
    topLine.backgroundColor = [UIColor colorWithWhite:0.78 alpha:1.0];
    topLine.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.inputBar addSubview:topLine];

    CGFloat sendW = 64.0;
    self.inputTextView = [[UITextView alloc] initWithFrame:CGRectMake(10, 8, w - sendW - 24, 36)];
    self.inputTextView.font = [UIFont systemFontOfSize:16];
    self.inputTextView.delegate = self;
    self.inputTextView.backgroundColor = [UIColor whiteColor];
    self.inputTextView.layer.cornerRadius = 16.0;
    self.inputTextView.layer.borderWidth = 0.5;
    self.inputTextView.layer.borderColor = [UIColor colorWithWhite:0.78 alpha:1.0].CGColor;
    self.inputTextView.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.inputBar addSubview:self.inputTextView];

    self.sendButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.sendButton.frame = CGRectMake(w - sendW - 8, 8, sendW, 36);
    [self.sendButton setTitle:@"Gui" forState:UIControlStateNormal];
    self.sendButton.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    self.sendButton.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [self.sendButton addTarget:self action:@selector(sendTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.inputBar addSubview:self.sendButton];

    [self.view addSubview:self.inputBar];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillChange:) name:UIKeyboardWillChangeFrameNotification object:nil];
    [self scrollToBottom];

    if ([ChatStore apiKey].length == 0) {
        [self showMissingKeyAlert];
    }
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)showMissingKeyAlert {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Chua co API Key"
                                                            message:@"App native chay truc tiep tren iOS (khong mo Safari). Bam Cai dat de dan Gemini API Key."
                                                     preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cai dat" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self openSettings];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"De sau" style:UIAlertActionStyleCancel handler:nil]];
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
    self.title = c[@"title"] ?: @"Gemini Native";
}

- (void)newChat {
    NSMutableDictionary *c = [ChatStore createNewChat];
    [self.chats insertObject:c atIndex:0];
    self.activeChatId = c[@"id"];
    [ChatStore setActiveChatId:self.activeChatId];
    [ChatStore saveChats:self.chats];
    [self updateTitleBar];
    [self.tableView reloadData];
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
        [self scrollToBottom];
    }
}

- (void)historyVCDidClearAll:(HistoryViewController *)vc {
    self.activeChatId = nil;
    [self ensureActiveChat];
    [self updateTitleBar];
    [self.tableView reloadData];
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
    if ([chat[@"title"] isEqualToString:@"Tro chuyen moi"]) {
        chat[@"title"] = text.length > 28 ? [[text substringToIndex:28] stringByAppendingString:@"..."] : text;
    }

    self.inputTextView.text = @"";
    self.sending = YES;
    self.sendButton.enabled = NO;
    [ChatStore saveChats:self.chats];
    [self updateTitleBar];
    [self.tableView reloadData];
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

        NSString *outText = error ? [NSString stringWithFormat:@"Loi: %@", error.localizedDescription] : (reply ?: @"");
        [msgs addObject:@{ @"role": @"assistant", @"text": outText }];
        [ChatStore saveChats:strongSelf.chats];
        [strongSelf.tableView reloadData];
        [strongSelf scrollToBottom];
    }];
}

- (void)scrollToBottom {
    NSArray *msgs = [self currentChat][@"messages"];
    if (msgs.count > 0) {
        NSIndexPath *idx = [NSIndexPath indexPathForRow:msgs.count - 1 inSection:0];
        [self.tableView scrollToRowAtIndexPath:idx atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }
}

- (void)keyboardWillChange:(NSNotification *)note {
    CGRect endFrame = [note.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGRect localFrame = [self.view convertRect:endFrame fromView:nil];
    CGFloat overlap = MAX(0.0, CGRectGetMaxY(self.view.bounds) - CGRectGetMinY(localFrame));
    CGFloat barH = 52.0;
    CGFloat w = CGRectGetWidth(self.view.bounds);
    CGFloat h = CGRectGetHeight(self.view.bounds);

    [UIView animateWithDuration:0.25 animations:^{
        self.inputBar.frame = CGRectMake(0, h - barH - overlap, w, barH);
        self.tableView.frame = CGRectMake(0, 0, w, h - barH - overlap);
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
    CGFloat maxW = CGRectGetWidth(tableView.bounds) * 0.72;
    CGRect rect = [text boundingRectWithSize:CGSizeMake(maxW, CGFLOAT_MAX)
                                    options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                 attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                    context:nil];
    return MAX(44.0, ceil(rect.size.height) + 22.0);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"MsgCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    UILabel *bubble = nil;
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellId];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        bubble = [[UILabel alloc] initWithFrame:CGRectZero];
        bubble.tag = 9001;
        bubble.numberOfLines = 0;
        bubble.font = [UIFont systemFontOfSize:15];
        bubble.layer.cornerRadius = 12.0;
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
    CGFloat maxBubbleW = rowW * 0.72;
    CGSize textSize = [text boundingRectWithSize:CGSizeMake(maxBubbleW - 20, CGFLOAT_MAX)
                                       options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                    attributes:@{NSFontAttributeName: [UIFont systemFontOfSize:15]}
                                       context:nil].size;

    CGFloat bw = ceil(textSize.width) + 20.0;
    CGFloat bh = ceil(textSize.height) + 14.0;
    CGFloat bx = isUser ? (rowW - bw - 12.0) : 12.0;
    bubble.frame = CGRectMake(bx, 4.0, bw, bh);
    bubble.text = text;
    bubble.backgroundColor = isUser ? [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0] : [UIColor colorWithWhite:0.90 alpha:1.0];
    bubble.textColor = isUser ? [UIColor whiteColor] : [UIColor blackColor];

    return cell;
}

@end
