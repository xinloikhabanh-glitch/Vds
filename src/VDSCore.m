#import "VDS.h"
#import <PhotosUI/PhotosUI.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreImage/CoreImage.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@interface VDSPicker : NSObject <PHPickerViewControllerDelegate>
@property (copy) void (^done)(NSArray<NSURL *> *);
@end
static VDSPicker *gPicker;
static BOOL gBusy;
static UILabel *gBanner;

static void VDSBanner(NSString *text) {
    [gBanner removeFromSuperview];
    gBanner = nil;
    UIWindow *w = [VDSCore top].view.window;
    if (!text || !w) return;
    gBanner = [[UILabel alloc] initWithFrame:CGRectMake(16, w.safeAreaInsets.top + 6, w.bounds.size.width - 32, 40)];
    gBanner.text = text;
    gBanner.textAlignment = NSTextAlignmentCenter;
    gBanner.font = [UIFont boldSystemFontOfSize:15];
    gBanner.textColor = UIColor.whiteColor;
    gBanner.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7];
    gBanner.layer.cornerRadius = 20;
    gBanner.clipsToBounds = YES;
    [w addSubview:gBanner];
}
static id<NSObject> gActivity;

@implementation VDSPicker
- (void)picker:(PHPickerViewController *)p didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [p dismissViewControllerAnimated:YES completion:nil];
    if (!results.count) return;
    NSMutableArray *slots = [NSMutableArray array];
    dispatch_group_t g = dispatch_group_create();
    for (NSUInteger i = 0; i < results.count; i++) {
        [slots addObject:NSNull.null];
        NSItemProvider *ip = results[i].itemProvider;
        NSString *type = [ip hasItemConformingToTypeIdentifier:UTTypeMovie.identifier] ? UTTypeMovie.identifier : UTTypeImage.identifier;
        dispatch_group_enter(g);
        [ip loadFileRepresentationForTypeIdentifier:type completionHandler:^(NSURL *url, NSError *e) {
            if (url) {
                NSString *name = [NSString stringWithFormat:@"%@.%@", NSUUID.UUID.UUIDString, url.pathExtension];
                NSURL *dst = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:name]];
                if ([NSFileManager.defaultManager copyItemAtURL:url toURL:dst error:nil])
                    @synchronized (slots) { slots[i] = dst; }
            }
            dispatch_group_leave(g);
        }];
    }
    dispatch_group_notify(g, dispatch_get_main_queue(), ^{
        [slots removeObject:NSNull.null];
        if (slots.count) self.done(slots);
        else [VDSCore alert:@"Không đọc được tệp" message:@"Hãy thử chọn lại."];
    });
}
@end

@implementation VDSCore
+ (UIViewController *)top {
    UIWindow *w = nil;
    for (UIWindow *x in UIApplication.sharedApplication.windows) if (x.isKeyWindow) w = x;
    UIViewController *vc = w.rootViewController;
    while (vc.presentedViewController && !vc.presentedViewController.isBeingDismissed) vc = vc.presentedViewController;
    return vc;
}
+ (void)alert:(NSString *)title message:(NSString *)msg {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [[self top] presentViewController:a animated:YES completion:nil];
}
+ (void)prompt:(NSString *)title done:(void (^)(NSString *))done {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [a addTextFieldWithConfigurationHandler:nil];
    [a addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Tiếp tục" style:UIAlertActionStyleDefault handler:^(id x) {
        done(a.textFields.firstObject.text ?: @"");
    }]];
    [[self top] presentViewController:a animated:YES completion:nil];
}
+ (void)pick:(NSString *)title images:(BOOL)imagesOnly many:(BOOL)many done:(void (^)(NSArray<NSURL *> *))done {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Chọn" style:UIAlertActionStyleDefault handler:^(id x) {
        PHPickerConfiguration *c = [PHPickerConfiguration new];
        c.selectionLimit = many ? 0 : 1;
        if (imagesOnly) c.filter = PHPickerFilter.imagesFilter;
        PHPickerViewController *p = [[PHPickerViewController alloc] initWithConfiguration:c];
        gPicker = [VDSPicker new];
        gPicker.done = done;
        p.delegate = gPicker;
        [[self top] presentViewController:p animated:YES completion:nil];
    }]];
    [[self top] presentViewController:a animated:YES completion:nil];
}

+ (NSArray<NSString *> *)decode:(NSArray<NSURL *> *)images {
    CIDetector *d = [CIDetector detectorOfType:CIDetectorTypeQRCode context:nil options:@{CIDetectorAccuracy: CIDetectorAccuracyHigh}];
    NSMutableArray *out = [NSMutableArray array];
    for (NSURL *u in images) {
        CIImage *img = [CIImage imageWithContentsOfURL:u];
        if (!img) continue;
        for (CIQRCodeFeature *f in [d featuresInImage:img])
            if (f.messageString) { [out addObject:f.messageString]; break; }
    }
    if (out.count != images.count) { [self alert:@"Có ảnh không đọc được QR" message:@"Dùng ảnh QR rõ nét, không bị cắt."]; return nil; }
    return out;
}
+ (void)pickQR:(BOOL)many done:(void (^)(NSArray<NSString *> *))done {
    [self pick:@"Chọn ảnh QR (theo thứ tự)" images:YES many:many done:^(NSArray *urls) {
        NSArray *q = [self decode:urls];
        if (q) done(q);
    }];
}

// jobs: @[@[qr, scene]]. chain = YES: đầu ra của QR trước là đầu vào của QR sau.
+ (void)run:(NSArray *)jobs index:(NSUInteger)i media:(NSURL *)media text:(NSString *)text chain:(BOOL)chain {
    if (i >= jobs.count) { gBusy = NO; VDSBanner(nil); [self alert:@"Hoàn tất" message:[NSString stringWithFormat:@"Đã nhập %lu lượt.", (unsigned long)jobs.count]]; return; }
    gBusy = YES;
    VDSBanner([NSString stringWithFormat:chain ? @"Đang nhập nhanh QR %lu/%lu cho khung hình" : @"Đang nhập QR khung hình %lu/%lu",
               (unsigned long)i + 1, (unsigned long)jobs.count]);
    [VDSBridge applyQR:jobs[i][0] scene:[jobs[i][1] integerValue] media:media text:text completion:^(NSURL *out, NSError *e) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (e || (chain && !out)) {
                gBusy = NO; VDSBanner(nil);
                [self alert:[NSString stringWithFormat:@"Dừng ở lượt %lu", (unsigned long)i + 1] message:e.localizedDescription ?: @"Không có đầu ra."];
                return;
            }
            [self run:jobs index:i + 1 media:(chain ? out : media) text:text chain:chain];
        });
    }];
}
// Hỏi media một lần; chỉ hỏi văn bản khi QR có lớp 3D.
+ (void)collectThenRun:(NSArray *)jobs chain:(BOOL)chain {
    [self pick:@"Chọn video hoặc ảnh" images:NO many:NO done:^(NSArray<NSURL *> *m) {
        BOOL needsText = NO;
        for (NSArray *j in jobs)
            if ([[VDSBridge layerKindsForQR:j[0]] containsObject:@(VDSLayerText)]) needsText = YES;
        if (needsText) [self prompt:@"Văn bản cho các lớp 3D" done:^(NSString *t) { [self run:jobs index:0 media:m[0] text:t chain:chain]; }];
        else [self run:jobs index:0 media:m[0] text:nil chain:chain];
    }];
}
+ (BOOL)ready {
    if (gBusy) { [self alert:@"Đang nhập QR" message:@"Đợi lượt hiện tại xong."]; return NO; }
    if (VDSBridge.isHooked) return YES;
    [self alert:@"Chưa nối hook" message:@"Vào Thông tin > Xuất class để nối hook trước."];
    return NO;
}
+ (void)execute:(NSArray<NSString *> *)qrs quick:(BOOL)quick {
    NSMutableArray *jobs = [NSMutableArray array];
    if (quick) {
        for (NSString *q in qrs) [jobs addObject:@[q, @(VDSBridge.currentScene)]];
    } else {
        NSArray *scenes = VDSBridge.scenesInRange;
        if (!scenes.count) { [self alert:@"Chưa chọn khoảng scene" message:@"Bấm Cài đặt đầu và Cài đặt cuối trước."]; return; }
        // Một QR: lặp cho mọi scene. Nhiều QR: ghép 1-1; thiếu QR thì scene còn lại
        // giữ nguyên, dư QR thì không dùng.
        NSUInteger n = qrs.count == 1 ? scenes.count : MIN(qrs.count, scenes.count);
        for (NSUInteger i = 0; i < n; i++) [jobs addObject:@[qrs.count == 1 ? qrs[0] : qrs[i], scenes[i]]];
    }
    [self collectThenRun:jobs chain:quick && qrs.count > 1];
}
+ (void)importLayers {
    if (![self ready]) return;
    // Nhập vào khung đang mở: dùng QR rỗng để bridge hiểu là "các lớp hiện tại".
    [self collectThenRun:@[@[@"", @(VDSBridge.currentScene)]] chain:NO];
}
+ (void)importManyQR {
    if (![self ready]) return;
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Nhập nhiều QR" message:nil preferredStyle:UIAlertControllerStyleAlert];
    for (NSString *t in @[@"Nhập một QR nhiều lần", @"Nhập nhiều QR"]) {
        BOOL many = [t isEqualToString:@"Nhập nhiều QR"];
        [a addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(id x) {
            [self pickQR:many done:^(NSArray *q) { [self execute:q quick:NO]; }];
        }]];
    }
    [a addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    [[self top] presentViewController:a animated:YES completion:nil];
}
+ (void)importQuickQR {
    if (![self ready]) return;
    [self pickQR:YES done:^(NSArray *q) { [self execute:q quick:YES]; }];
}

#pragma mark Macro
+ (NSArray<NSDictionary *> *)macros { return [NSUserDefaults.standardUserDefaults arrayForKey:@"vds.macros"] ?: @[]; }
+ (void)saveMacros:(NSArray *)m { [NSUserDefaults.standardUserDefaults setObject:m forKey:@"vds.macros"]; }
+ (void)deleteMacroAt:(NSInteger)i {
    NSMutableArray *m = [self.macros mutableCopy];
    [m removeObjectAtIndex:i];
    [self saveMacros:m];
}
+ (void)createMacro:(void (^)(void))refresh {
    [self prompt:@"Tên macro" done:^(NSString *name) {
        if (!name.length) return;
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Loại macro" message:nil preferredStyle:UIAlertControllerStyleAlert];
        for (NSString *t in @[@"Nhập nhanh QR", @"Nhập nhiều QR"]) {
            [a addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(id x) {
                [self pickQR:YES done:^(NSArray *q) {
                    [self saveMacros:[self.macros arrayByAddingObject:@{@"name": name, @"quick": @([t isEqualToString:@"Nhập nhanh QR"]), @"qr": q}]];
                    refresh();
                    [self alert:@"Đã lưu macro" message:name];
                }];
            }]];
        }
        [[self top] presentViewController:a animated:YES completion:nil];
    }];
}
+ (void)runMacro:(NSDictionary *)m {
    if ([self ready]) [self execute:m[@"qr"] quick:[m[@"quick"] boolValue]];
}

#pragma mark Beat
+ (NSArray<NSNumber *> *)beats:(NSURL *)url {
    AVURLAsset *asset = [AVURLAsset assetWithURL:url];
    AVAssetTrack *track = [asset tracksWithMediaType:AVMediaTypeAudio].firstObject;
    if (!track) return nil;
    AVAssetReader *r = [AVAssetReader assetReaderWithAsset:asset error:nil];
    AVAssetReaderTrackOutput *o = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:track outputSettings:@{
        AVFormatIDKey: @(kAudioFormatLinearPCM), AVSampleRateKey: @44100, AVNumberOfChannelsKey: @1,
        AVLinearPCMBitDepthKey: @32, AVLinearPCMIsFloatKey: @YES, AVLinearPCMIsNonInterleaved: @NO}];
    [r addOutput:o];
    if (![r startReading]) return nil;
    NSMutableData *pcm = [NSMutableData data];
    CMSampleBufferRef buf;
    while ((buf = [o copyNextSampleBuffer])) {
        CMBlockBufferRef b = CMSampleBufferGetDataBuffer(buf);
        size_t len = CMBlockBufferGetDataLength(b), old = pcm.length;
        pcm.length = old + len;
        CMBlockBufferCopyDataBytes(b, 0, len, (char *)pcm.mutableBytes + old);
        CFRelease(buf);
    }
    const float *x = pcm.bytes;
    NSInteger hop = 1024, n = (NSInteger)(pcm.length / sizeof(float)) / hop;
    if (n < 4) return @[];
    float *flux = calloc(n, sizeof(float)), prev = 0;
    for (NSInteger i = 0; i < n; i++) {   // độ tăng năng lượng giữa hai khung
        float e = 0;
        for (NSInteger k = 0; k < hop; k++) e += x[i * hop + k] * x[i * hop + k];
        e = sqrtf(e / hop);
        flux[i] = MAX(0, e - prev);
        prev = e;
    }
    NSMutableArray *out = [NSMutableArray array];
    double last = -1;
    for (NSInteger i = 1; i < n - 1; i++) {
        float sum = 0; NSInteger a = MAX(0, i - 20), b = MIN(n, i + 20);
        for (NSInteger k = a; k < b; k++) sum += flux[k];
        double t = i * hop / 44100.0;
        if (flux[i] > 1.6f * sum / (b - a) + 0.01f && flux[i] >= flux[i-1] && flux[i] >= flux[i+1] && t - last > 0.25) {
            [out addObject:@(t)];
            last = t;
        }
    }
    free(flux);
    return out;
}
+ (void)autoBeat {
    [self pick:@"Chọn video cần chia beat" images:NO many:NO done:^(NSArray<NSURL *> *u) {
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSArray *b = [self beats:u[0]];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (!b.count) { [self alert:@"Không tìm thấy beat" message:@"Video cần có âm thanh rõ nhịp."]; return; }
                if ([VDSBridge markBeats:b]) return;
                NSMutableArray *s = [NSMutableArray array];
                for (NSNumber *t in b) [s addObject:[NSString stringWithFormat:@"%.3f", t.doubleValue]];
                UIPasteboard.generalPasteboard.string = [s componentsJoinedByString:@"\n"];
                [self alert:[NSString stringWithFormat:@"Tìm thấy %lu beat", (unsigned long)b.count] message:@"Đã sao chép mốc thời gian (giây)."];
            });
        });
    }];
}
// Chỉ xin iOS ưu tiên tiến trình. iOS không cho ép P-core / Neural Engine / GPU.
+ (void)setBoost:(BOOL)on {
    if (on && !gActivity) {
        gActivity = [NSProcessInfo.processInfo beginActivityWithOptions:NSActivityUserInitiated | NSActivityLatencyCritical reason:@"VDS export"];
    } else if (!on && gActivity) {
        [NSProcessInfo.processInfo endActivity:gActivity];
        gActivity = nil;
    }
    UIApplication.sharedApplication.idleTimerDisabled = on;
}
@end
