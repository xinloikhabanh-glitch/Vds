#import <UIKit/UIKit.h>
#import <Photos/Photos.h>
#import <objc/runtime.h>
#import "VDSMenuView.h"
#import "VDSMacroManager.h"

// ==================== GLOBAL STATE ====================
static VDSMenuView *gMenuView = nil;
static UIButton *gFloatButton = nil;
static BOOL gOptimizeEnabled = NO;
static BOOL gMenuVisible = NO;

// Forward declarations
@interface VDSToolController : NSObject <VDSMenuViewDelegate>
+ (instancetype)shared;
- (void)showMenu;
- (void)hideMenu;
- (void)showAlert:(NSString *)title message:(NSString *)msg;
@end

// ==================== FLOATING BUTTON ====================
static void CreateFloatingButton(void) {
    if (gFloatButton) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = nil;
        for (UIWindow *w in [UIApplication sharedApplication].windows) {
            if (w.isKeyWindow) {
                window = w;
                break;
            }
        }
        if (!window) window = [UIApplication sharedApplication].keyWindow;
        if (!window) return;

        gFloatButton = [UIButton buttonWithType:UIButtonTypeCustom];
        gFloatButton.frame = CGRectMake(window.bounds.size.width - 70, window.bounds.size.height - 180, 56, 56);
        gFloatButton.backgroundColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.85];
        gFloatButton.layer.cornerRadius = 28;
        gFloatButton.layer.shadowColor = [UIColor blackColor].CGColor;
        gFloatButton.layer.shadowOpacity = 0.4;
        gFloatButton.layer.shadowRadius = 8;
        gFloatButton.layer.shadowOffset = CGSizeMake(0, 4);
        [gFloatButton setTitle:@"VDS" forState:UIControlStateNormal];
        gFloatButton.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
        [gFloatButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

        // Glass border
        gFloatButton.layer.borderWidth = 1.5;
        gFloatButton.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.4].CGColor;

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:[VDSToolController shared] action:@selector(handlePan:)];
        [gFloatButton addGestureRecognizer:pan];

        [gFloatButton addTarget:[VDSToolController shared] action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];

        [window addSubview:gFloatButton];
        gFloatButton.alpha = 0;
        [UIView animateWithDuration:0.4 animations:^{
            gFloatButton.alpha = 1;
        }];
    });
}

// ==================== CONTROLLER ====================
@implementation VDSToolController

+ (instancetype)shared {
    static VDSToolController *ctrl;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        ctrl = [[VDSToolController alloc] init];
    });
    return ctrl;
}

- (void)toggleMenu {
    if (gMenuVisible) {
        [self hideMenu];
    } else {
        [self showMenu];
    }
}

- (void)showMenu {
    if (gMenuView) return;

    UIWindow *window = gFloatButton.window;
    if (!window) return;

    CGFloat width = MIN(window.bounds.size.width - 40, 340);
    CGFloat height = MIN(window.bounds.size.height * 0.72, 580);

    gMenuView = [[VDSMenuView alloc] initWithFrame:CGRectMake(0, 0, width, height)];
    gMenuView.center = window.center;
    gMenuView.delegate = self;
    gMenuView.optimizeEnabled = gOptimizeEnabled;

    [window addSubview:gMenuView];
    [gMenuView show];
    gMenuVisible = YES;

    // Dim background
    UIView *dim = [[UIView alloc] initWithFrame:window.bounds];
    dim.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.35];
    dim.tag = 998877;
    dim.alpha = 0;
    [window insertSubview:dim belowSubview:gMenuView];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hideMenu)];
    [dim addGestureRecognizer:tap];
    [UIView animateWithDuration:0.25 animations:^{
        dim.alpha = 1;
    }];
}

- (void)hideMenu {
    if (!gMenuView) return;
    UIWindow *window = gMenuView.window;
    [gMenuView hide];
    gMenuView = nil;
    gMenuVisible = NO;

    UIView *dim = [window viewWithTag:998877];
    [UIView animateWithDuration:0.25 animations:^{
        dim.alpha = 0;
    } completion:^(BOOL finished) {
        [dim removeFromSuperview];
    }];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    UIView *btn = pan.view;
    CGPoint translation = [pan translationInView:btn.superview];
    btn.center = CGPointMake(btn.center.x + translation.x, btn.center.y + translation.y);
    [pan setTranslation:CGPointZero inView:btn.superview];

    if (pan.state == UIGestureRecognizerStateEnded) {
        CGRect bounds = btn.superview.bounds;
        CGFloat x = btn.center.x;
        CGFloat y = MAX(60, MIN(bounds.size.height - 60, btn.center.y));
        x = (x < bounds.size.width / 2) ? 40 : bounds.size.width - 40;
        [UIView animateWithDuration:0.3 delay:0 usingSpringWithDamping:0.7 initialSpringVelocity:0.5 options:0 animations:^{
            btn.center = CGPointMake(x, y);
        } completion:nil];
    }
}

- (void)showAlert:(NSString *)title message:(NSString *)msg {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        UIViewController *top = [self topViewController];
        [top presentViewController:alert animated:YES completion:nil];
    });
}

- (UIViewController *)topViewController {
    UIViewController *top = [UIApplication sharedApplication].keyWindow.rootViewController;
    while (top.presentedViewController) {
        top = top.presentedViewController;
    }
    return top;
}

#pragma mark - VDSMenuViewDelegate

- (void)menuDidSelectImportLayer {
    [self hideMenu];
    /*
     * TODO: Reverse Video Star để tìm:
     * - Class quản lý Multi-Scene / Layer list
     * - Method mở picker ảnh/video cho từng layer
     * - Phân biệt layer loại: Video / Image / 3D Text / Empty / Color
     *
     * Hiện tại chỉ hiện hướng dẫn.
     */
    [self showAlert:@"Nhập Lớp"
            message:@"Chức năng này sẽ quét các lớp trong khung hình hiện tại.\n\n• Layer Video/Image → cho chọn media\n• Layer 3D (Text) → yêu cầu nhập text thay thế\n• Layer rỗng / màu → giữ nguyên\n\nBạn cần reverse class layer của Video Star để hoàn thiện."];
}

- (void)menuDidSelectImportMultiQR {
    [self hideMenu];
    /*
     * Logic mong muốn:
     * 1. Người dùng đã set Start + End scene trong Hợp nhất
     * 2. Chọn chế độ: 1 QR lặp lại / Nhiều QR khác nhau
     * 3. Chọn ảnh/video QR
     * 4. Tự động điền vào từng frame trong khoảng
     */
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Nhập Nhiều QR"
                                                                   message:@"Chọn chế độ"
                                                            preferredStyle:UIAlertControllerStyleActionSheet];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Nhập Một QR Nhiều Lần" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self showAlert:@"Một QR Nhiều Lần"
                message:@"Sẽ dùng 1 ảnh/video QR duy nhất điền liên tục vào tất cả frame trong khoảng Start-End.\n\nCần reverse logic scene range + QR layer injection."];
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Nhập Nhiều QR" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self showAlert:@"Nhiều QR"
                message:@"Cho phép chọn nhiều QR khác nhau, lần lượt điền vào từng frame.\n\nCần implement picker + injection loop."];
    }]];

    [sheet addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];

    UIViewController *top = [self topViewController];
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        sheet.popoverPresentationController.sourceView = gFloatButton;
        sheet.popoverPresentationController.sourceRect = gFloatButton.bounds;
    }
    [top presentViewController:sheet animated:YES completion:nil];
}

- (void)menuDidSelectImportQuickQR {
    [self hideMenu];
    /*
     * Cơ chế đặc biệt:
     * QR1 → nhập bình thường
     * QR2 → lấy media sau khi QR1 đã nhập
     * QR3 → lấy media sau QR2
     * ...
     * Chỉ áp dụng cho 1 khung hình hiện tại.
     */
    [self showAlert:@"Nhập Nhanh QR"
            message:@"Chức năng nhập 1 hoặc nhiều QR vào đúng khung hình đang chọn.\n\nCơ chế chuỗi:\nQR thứ n sẽ lấy media của kết quả sau khi nhập QR thứ (n-1).\n\nCần reverse để tìm current frame + QR slot."];
}

- (void)menuDidSelectAutoBeat {
    [self hideMenu];
    [self showAlert:@"Auto Chia Beat"
            message:@"Chức năng tự động phát hiện beat của audio và chia scene/keyframe.\n\nCó thể dùng AVAudioEngine + peak detection hoặc tích hợp thư viện beat tracking.\n\nHiện đang để stub."];
}

- (void)menuDidSelectCreateMacro {
    [self hideMenu];

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Tạo Macro"
                                                                   message:@"Nhập tên macro"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.placeholder = @"Tên macro...";
    }];

    [alert addAction:[UIAlertAction actionWithTitle:@"Nhập Nhanh QR" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *name = alert.textFields.firstObject.text ?: @"Macro Nhanh";
        // TODO: Thực tế sẽ mở picker QR rồi lưu data
        [[VDSMacroManager shared] addMacroWithName:name type:@"quick" qrData:@[]];
        [self showAlert:@"Đã tạo" message:[NSString stringWithFormat:@"Macro \"%@\" (Nhập Nhanh QR) đã được lưu.\nBạn có thể chạy lại từ Kho Macro.", name]];
    }]];

    [alert addAction:[UIAlertAction actionWithTitle:@"Nhập Nhiều QR" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *name = alert.textFields.firstObject.text ?: @"Macro Nhiều";
        [[VDSMacroManager shared] addMacroWithName:name type:@"multi" qrData:@[]];
        [self showAlert:@"Đã tạo" message:[NSString stringWithFormat:@"Macro \"%@\" (Nhập Nhiều QR) đã được lưu.", name]];
    }]];

    [alert addAction:[UIAlertAction actionWithTitle:@"Hủy" style:UIAlertActionStyleCancel handler:nil]];
    [[self topViewController] presentViewController:alert animated:YES completion:nil];
}

- (void)menuDidSelectMacro:(NSDictionary *)macro {
    [self hideMenu];
    NSString *type = macro[@"type"] ?: @"multi";
    NSString *name = macro[@"name"] ?: @"Macro";
    [self showAlert:@"Chạy Macro"
            message:[NSString stringWithFormat:@"Đang chạy macro: %@\nLoại: %@\n\n(Stub – cần gắn logic QR thực tế)", name, type]];
}

- (void)menuDidDeleteMacroAtIndex:(NSInteger)index {
    [[VDSMacroManager shared] removeMacroAtIndex:index];
}

- (void)menuDidToggleOptimize:(BOOL)enabled {
    gOptimizeEnabled = enabled;
    [[NSUserDefaults standardUserDefaults] setBool:enabled forKey:@"VDSTool_OptimizeExport"];
    [[NSUserDefaults standardUserDefaults] synchronize];

    if (enabled) {
        [self showAlert:@"Tối Ưu Bật"
                message:@"Đã bật ép Neural Engine + Metal GPU + P-Cores khi xuất clip.\n\nLưu ý: Hiệu quả thực tế phụ thuộc vào việc hook đúng điểm export của Video Star."];
    }
}

- (void)menuDidSelectDumpHooks {
    [self hideMenu];

    // Show loading
    UIAlertController *loading = [UIAlertController alertControllerWithTitle:@"Đang quét..."
                                                                     message:@"Đang quét class & method liên quan Layer / Scene / QR / Export...\nVui lòng đợi."
                                                              preferredStyle:UIAlertControllerStyleAlert];
    UIViewController *top = [self topViewController];
    [top presentViewController:loading animated:YES completion:nil];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
        NSMutableString *report = [NSMutableString string];
        [report appendString:@"========================================\n"];
        [report appendString:@"VDS Tool – Auto Hook Dump\n"];
        [report appendString:@"Video Star Runtime Class Scan\n"];
        [report appendString:[NSString stringWithFormat:@"Time: %@\n", [NSDate date]]];
        [report appendString:@"========================================\n\n"];

        // Keywords quan trọng
        NSArray *keywords = @[
            @"Layer", @"Scene", @"QR", @"Qr", @"Multi", @"Frame",
            @"Export", @"Render", @"Text", @"Media", @"Clip",
            @"Keyframe", @"Track", @"Composition", @"Node",
            @"Import", @"Picker", @"Asset", @"Timeline",
            @"Beat", @"Audio", @"Project", @"Editor"
        ];

        unsigned int classCount = 0;
        Class *classes = objc_copyClassList(&classCount);

        NSMutableArray *matchedClasses = [NSMutableArray array];
        NSMutableDictionary *classMethods = [NSMutableDictionary dictionary];

        for (unsigned int i = 0; i < classCount; i++) {
            Class cls = classes[i];
            NSString *className = NSStringFromClass(cls);
            if (!className) continue;

            // Bỏ qua class hệ thống quá phổ biến
            if ([className hasPrefix:@"NS"] ||
                [className hasPrefix:@"UI"] ||
                [className hasPrefix:@"CA"] ||
                [className hasPrefix:@"_"] ||
                [className hasPrefix:@"OS_"] ||
                [className hasPrefix:@"Swift"] ||
                [className hasPrefix:@"__"]) {
                continue;
            }

            BOOL matched = NO;
            for (NSString *kw in keywords) {
                if ([className rangeOfString:kw options:NSCaseInsensitiveSearch].location != NSNotFound) {
                    matched = YES;
                    break;
                }
            }
            if (!matched) continue;

            [matchedClasses addObject:className];

            // Lấy methods
            unsigned int methodCount = 0;
            Method *methods = class_copyMethodList(cls, &methodCount);
            NSMutableArray *interestingMethods = [NSMutableArray array];

            for (unsigned int j = 0; j < methodCount; j++) {
                SEL sel = method_getName(methods[j]);
                NSString *selName = NSStringFromSelector(sel);
                if (!selName) continue;

                // Lọc method có vẻ hữu ích
                BOOL useful = NO;
                NSArray *methodKW = @[@"layer", @"scene", @"qr", @"import", @"export", @"media",
                                      @"image", @"video", @"text", @"frame", @"set", @"add",
                                      @"insert", @"replace", @"pick", @"select", @"current",
                                      @"start", @"end", @"range", @"beat", @"render"];
                for (NSString *mkw in methodKW) {
                    if ([selName rangeOfString:mkw options:NSCaseInsensitiveSearch].location != NSNotFound) {
                        useful = YES;
                        break;
                    }
                }
                if (useful || methodCount < 25) { // nếu class nhỏ thì lấy hết
                    [interestingMethods addObject:selName];
                }
            }
            free(methods);

            if (interestingMethods.count > 0) {
                classMethods[className] = interestingMethods;
            }
        }
        free(classes);

        // Sắp xếp
        [matchedClasses sortUsingSelector:@selector(compare:)];

        [report appendFormat:@"Tìm thấy %lu class liên quan:\n\n", (unsigned long)matchedClasses.count];

        for (NSString *clsName in matchedClasses) {
            [report appendFormat:@"@interface %@ : ...\n", clsName];
            NSArray *methods = classMethods[clsName];
            if (methods.count > 0) {
                for (NSString *m in methods) {
                    [report appendFormat:@"  - (void)%@;\n", m];
                }
            } else {
                [report appendString:@"  (không có method nổi bật)\n"];
            }
            [report appendString:@"@end\n\n"];
        }

        [report appendString:@"\n========================================\n"];
        [report appendString:@"Hướng dẫn:\n"];
        [report appendString:@"1. Copy toàn bộ nội dung này\n"];
        [report appendString:@"2. Tìm class có vẻ quản lý Layer / Scene / QR\n"];
        [report appendString:@"3. Dùng Frida / Cycript / Hopper để xác nhận\n"];
        [report appendString:@"4. Viết %hook vào Tweak.xm\n"];
        [report appendString:@"========================================\n"];

        // Ghi file
        NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
        NSString *path = [docs stringByAppendingPathComponent:@"VDSTool_HookDump.txt"];
        NSError *err = nil;
        [report writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:&err];

        // Cũng copy vào pasteboard
        dispatch_async(dispatch_get_main_queue(), ^{
            [loading dismissViewControllerAnimated:YES completion:^{
                UIPasteboard.generalPasteboard.string = report;

                NSString *msg;
                if (err) {
                    msg = [NSString stringWithFormat:@"Đã quét xong %lu class.\n\nĐã copy vào Clipboard.\n\nLỗi ghi file: %@", (unsigned long)matchedClasses.count, err.localizedDescription];
                } else {
                    msg = [NSString stringWithFormat:@"Đã quét xong %lu class liên quan.\n\n✅ Đã copy toàn bộ vào Clipboard\n✅ Đã lưu file:\n%@", (unsigned long)matchedClasses.count, path];
                }

                UIAlertController *result = [UIAlertController alertControllerWithTitle:@"Quét Hook Hoàn Tất"
                                                                               message:msg
                                                                        preferredStyle:UIAlertControllerStyleAlert];
                [result addAction:[UIAlertAction actionWithTitle:@"Xem nhanh" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    // Hiện 1 phần nội dung
                    NSString *preview = [report length] > 1500 ? [[report substringToIndex:1500] stringByAppendingString:@"\n\n... (xem đầy đủ trong Clipboard hoặc file)"] : report;
                    [self showAlert:@"Preview Dump" message:preview];
                }]];
                [result addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
                [[self topViewController] presentViewController:result animated:YES completion:nil];
            }];
        });
    });
}

- (void)menuDidTapZalo {
    [self hideMenu];
    NSURL *url = [NSURL URLWithString:@"https://zalo.me/84966674509"];
    if ([[UIApplication sharedApplication] canOpenURL:url]) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}

@end

// ==================== HOOKS ====================

%hook UIApplication

- (void)setDelegate:(id)delegate {
    %orig;
    // Delay tạo floating button sau khi app đã load xong
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        CreateFloatingButton();
        gOptimizeEnabled = [[NSUserDefaults standardUserDefaults] boolForKey:@"VDSTool_OptimizeExport"];
    });
}

%end

// Ví dụ hook export (bạn cần tìm đúng class/method thực tế của Video Star)
/*
%hook VSExportManager   // ← tên class giả định, phải reverse thật

- (void)startExport {
    if (gOptimizeEnabled) {
        // Ép high priority
        [[NSThread currentThread] setThreadPriority:1.0];
        // Có thể set Metal device priority, neural engine request...
        NSLog(@"[VDSTool] Optimize Export ON – forcing high performance");
    }
    %orig;
}

%end
*/

%ctor {
    NSLog(@"[VDSTool] Loaded – VDS Tool Version Pro by HgHeius Developer");
}
