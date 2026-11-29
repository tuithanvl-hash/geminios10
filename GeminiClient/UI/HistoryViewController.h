#import <UIKit/UIKit.h>

@class HistoryViewController;

@protocol HistoryViewControllerDelegate <NSObject>
- (void)historyVC:(HistoryViewController *)vc didSelectChatId:(NSString *)chatId;
- (void)historyVCDidClearAll:(HistoryViewController *)vc;
@end

@interface HistoryViewController : UITableViewController
@property (nonatomic, weak) id<HistoryViewControllerDelegate> delegate;
@property (nonatomic, strong) NSMutableArray *chats;
@property (nonatomic, copy) NSString *activeChatId;
@end
