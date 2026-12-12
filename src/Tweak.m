#import "VDS.h"

@interface VDSLauncher : NSObject
@end
@implementation VDSLauncher {
    UIButton *_button;
    VDSMenu *_menu;
}
- (void)install {
    UIWindow *w = VDSCore.top.view.window;
    if (!w) { // app chưa dựng xong giao diện
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [self install]; });
        return;
    }
    _button = [UIButton buttonWithType:UIButtonTypeSystem];
    _button.frame = CGRectMake(12, 120, 52, 52);
    _button.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
    _button.layer.cornerRadius = 26;
    [_button setTitle:@"VDS" forState:UIControlStateNormal];
    [_button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [_button addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside];
    [_button addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    [w addSubview:_button];
    [VDSCore setBoost:[NSUserDefaults.standardUserDefaults boolForKey:@"vds.boost"]];
}
- (void)toggle {
    UIWindow *w = _button.window;
    if (!_menu) {
        CGSize s = CGSizeMake(MIN(340, w.bounds.size.width - 24), MIN(420, w.bounds.size.height - 40));
        _menu = [[VDSMenu alloc] initWithFrame:CGRectMake(0, 0, s.width, s.height)];
        _menu.hidden = YES;
        [w addSubview:_menu];
    }
    _menu.center = CGPointMake(CGRectGetMidX(w.bounds), CGRectGetMidY(w.bounds));
    _menu.hidden = !_menu.hidden;
    [w bringSubviewToFront:_menu];
    [w bringSubviewToFront:_button];
}
- (void)drag:(UIPanGestureRecognizer *)g {
    _button.center = [g locationInView:_button.superview];
}
@end

static VDSLauncher *gLauncher;
__attribute__((constructor)) static void VDSInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        gLauncher = [VDSLauncher new];
        [gLauncher install];
    });
}
