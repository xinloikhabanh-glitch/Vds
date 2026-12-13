#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol VDSMenuViewDelegate <NSObject>
- (void)menuDidSelectImportLayer;
- (void)menuDidSelectImportMultiQR;
- (void)menuDidSelectImportQuickQR;
- (void)menuDidSelectAutoBeat;
- (void)menuDidSelectCreateMacro;
- (void)menuDidSelectMacro:(NSDictionary *)macro;
- (void)menuDidDeleteMacroAtIndex:(NSInteger)index;
- (void)menuDidToggleOptimize:(BOOL)enabled;
- (void)menuDidSelectDumpHooks;
- (void)menuDidTapZalo;
@end

@interface VDSMenuView : UIView

@property (nonatomic, weak) id<VDSMenuViewDelegate> delegate;
@property (nonatomic, assign) BOOL optimizeEnabled;

- (instancetype)initWithFrame:(CGRect)frame;
- (void)reloadMacros;
- (void)show;
- (void)hide;

@end

NS_ASSUME_NONNULL_END
