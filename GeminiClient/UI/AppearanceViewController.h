#import <UIKit/UIKit.h>

@class AppearanceViewController;

@protocol AppearanceViewControllerDelegate <NSObject>
- (void)appearanceDidChange:(AppearanceViewController *)vc;
@end

@interface AppearanceViewController : UIViewController
@property (nonatomic, weak) id<AppearanceViewControllerDelegate> delegate;
@end
