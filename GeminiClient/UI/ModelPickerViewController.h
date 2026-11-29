#import <UIKit/UIKit.h>

@class ModelPickerViewController;

@protocol ModelPickerViewControllerDelegate <NSObject>
- (void)modelPickerDidFinish:(ModelPickerViewController *)vc;
@end

@interface ModelPickerViewController : UIViewController
@property (nonatomic, weak) id<ModelPickerViewControllerDelegate> delegate;
@property (nonatomic, assign) BOOL sheetMode;
@end
