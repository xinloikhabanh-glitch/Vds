#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, VDSLayerKind) { VDSLayerVideo, VDSLayerText, VDSLayerEmpty, VDSLayerColor };

/// Cầu nối tới hàm nội bộ Video Star. Điền trong VDSBridge.m sau khi dump class.
@interface VDSBridge : NSObject
+ (BOOL)isHooked;
+ (NSArray<NSNumber *> *)scenesInRange;               // scene giữa Cài đặt đầu / cuối
+ (NSInteger)currentScene;
+ (NSArray<NSNumber *> *)layerKindsForQR:(NSString *)qr;
+ (void)applyQR:(NSString *)qr scene:(NSInteger)scene media:(NSURL *)media text:(NSString *)text
     completion:(void (^)(NSURL *output, NSError *error))done;
+ (BOOL)markBeats:(NSArray<NSNumber *> *)seconds;
+ (NSString *)dumpRuntime;
@end

@interface VDSCore : NSObject
+ (UIViewController *)top;
+ (void)alert:(NSString *)title message:(NSString *)msg;
+ (void)prompt:(NSString *)title done:(void (^)(NSString *text))done;
+ (void)pick:(NSString *)title images:(BOOL)imagesOnly many:(BOOL)many done:(void (^)(NSArray<NSURL *> *))done;
+ (void)importLayers;
+ (void)importManyQR;
+ (void)importQuickQR;
+ (void)autoBeat;
+ (void)runMacro:(NSDictionary *)macro;
+ (void)createMacro:(void (^)(void))refresh;
+ (NSArray<NSDictionary *> *)macros;
+ (void)deleteMacroAt:(NSInteger)i;
+ (void)setBoost:(BOOL)on;
@end

@interface VDSMenu : UIView <UITableViewDataSource, UITableViewDelegate>
@end
