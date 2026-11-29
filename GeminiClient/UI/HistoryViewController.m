#import "HistoryViewController.h"

@implementation HistoryViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Lịch sử trò chuyện";
    self.tableView.backgroundColor = [UIColor colorWithRed:0.94 green:0.94 blue:0.96 alpha:1.0];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                                                          target:self
                                                                                          action:@selector(doneTapped)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Xóa hết"
                                                                             style:UIBarButtonItemStylePlain
                                                                            target:self
                                                                            action:@selector(clearAllTapped)];
}

- (void)doneTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)clearAllTapped {
    [self.chats removeAllObjects];
    [self.tableView reloadData];
    if ([self.delegate respondsToSelector:@selector(historyVCDidClearAll:)]) {
        [self.delegate historyVCDidClearAll:self];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.chats.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"ChatHistoryCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
    }
    NSDictionary *chat = self.chats[indexPath.row];
    NSString *cid = chat[@"id"] ?: @"";
    NSArray *msgs = chat[@"messages"];
    NSUInteger count = [msgs isKindOfClass:[NSArray class]] ? msgs.count : 0;

    cell.textLabel.text = chat[@"title"] ?: @"Trò chuyện mới";
    cell.textLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu tin nhắn", (unsigned long)count];
    cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.48 alpha:1.0];
    cell.accessoryType = [cid isEqualToString:self.activeChatId] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *chat = self.chats[indexPath.row];
    NSString *cid = chat[@"id"];
    [self dismissViewControllerAnimated:YES completion:^{
        if ([self.delegate respondsToSelector:@selector(historyVC:didSelectChatId:)]) {
            [self.delegate historyVC:self didSelectChatId:cid];
        }
    }];
}

@end
