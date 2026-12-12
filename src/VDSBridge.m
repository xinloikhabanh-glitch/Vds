#import "VDS.h"
#import <objc/runtime.h>

// CHƯA NỐI VỚI VIDEO STAR: tên class/hàm nội bộ phải lấy từ app thật.
// Dùng nút "Xuất class để nối hook", rồi thay thân các hàm dưới đây và đổi isHooked = YES.
@implementation VDSBridge
+ (BOOL)isHooked { return NO; }
+ (NSArray<NSNumber *> *)scenesInRange { return @[]; }
+ (NSInteger)currentScene { return 0; }
+ (NSArray<NSNumber *> *)layerKindsForQR:(NSString *)qr { return @[@(VDSLayerVideo)]; }
+ (void)applyQR:(NSString *)qr scene:(NSInteger)scene media:(NSURL *)media text:(NSString *)text
     completion:(void (^)(NSURL *, NSError *))done {
    // Quy tắc lớp: Video <- media, Văn bản 3D <- text, Rỗng và Màu giữ nguyên.
    done(nil, [NSError errorWithDomain:@"VDS" code:1
        userInfo:@{NSLocalizedDescriptionKey: @"Chưa nối hook với Video Star."}]);
}
+ (BOOL)markBeats:(NSArray<NSNumber *> *)seconds { return NO; }

+ (NSString *)dumpRuntime {
    NSMutableString *s = [NSMutableString string];
    unsigned int n = 0;
    const char **names = objc_copyClassNamesForImage(NSBundle.mainBundle.executablePath.UTF8String, &n);
    for (unsigned int i = 0; i < n; i++) {
        Class c = objc_getClass(names[i]);
        [s appendFormat:@"\n@ %s : %s\n", names[i], c && class_getSuperclass(c) ? class_getName(class_getSuperclass(c)) : "-"];
        unsigned int m = 0;
        Method *list = class_copyMethodList(c, &m);
        for (unsigned int j = 0; j < m; j++) [s appendFormat:@"  %@\n", NSStringFromSelector(method_getName(list[j]))];
        free(list);
    }
    free(names);
    NSArray *wanted = @[@"readQRCode:", @"selectedCode:withImageData:", @"importedData:code:", @"startImport:",
        @"importNewPreset:keyFrameAction:qrDurationInFrames:", @"setupImage:layerNum:layerType:clearMask:",
        @"sceneIndex", @"startScene", @"lastScene", @"seekToNextScene", @"layers", @"isNullLayer", @"is3DLayer",
        @"prepLayersForCreate", @"renderLayersAtFrame:"];
    [s insertString:@"\n--- HẾT PHẦN CẦN NỐI ---\n" atIndex:0];
    int total = objc_getClassList(NULL, 0);
    Class *all = (Class *)malloc(sizeof(Class) * total);
    total = objc_getClassList(all, total);
    for (int i = 0; i < total; i++) {
        const char *image = class_getImageName(all[i]);
        if (!image || ![@(image) containsString:NSBundle.mainBundle.bundlePath.lastPathComponent]) continue;
        unsigned int m = 0;
        Method *list = class_copyMethodList(all[i], &m);
        for (unsigned int j = 0; j < m; j++) {
            NSString *sel = NSStringFromSelector(method_getName(list[j]));
            if ([wanted containsObject:sel])
                [s insertString:[NSString stringWithFormat:@"%s %@ %s\n", class_getName(all[i]), sel, method_getTypeEncoding(list[j])] atIndex:0];
        }
        free(list);
    }
    free(all);
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"vds_classes.txt"];
    [s writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    return path;
}
@end
