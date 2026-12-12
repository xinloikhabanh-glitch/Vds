#import "VDS.h"

@implementation VDSMenu {
    UITableView *_table;
    UISegmentedControl *_tabs;
}
- (instancetype)initWithFrame:(CGRect)frame {
    if (!(self = [super initWithFrame:frame])) return nil;
    UIVisualEffect *fx = nil;
    Class glass = NSClassFromString(@"UIGlassEffect"); // Liquid Glass thật trên iOS 26
    if (glass) fx = [glass new];
    if (!fx) fx = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    UIVisualEffectView *bg = [[UIVisualEffectView alloc] initWithEffect:fx];
    bg.frame = self.bounds;
    bg.layer.cornerRadius = 30;
    bg.layer.cornerCurve = kCACornerCurveContinuous;
    bg.layer.borderWidth = 0.6;
    bg.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.35].CGColor;
    bg.clipsToBounds = YES;
    [self addSubview:bg];
    UIView *c = bg.contentView;
    CGFloat w = frame.size.width;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16, 16, w - 32, 26)];
    title.text = @"VDS Tool Version Pro";
    title.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
    UILabel *sub = [[UILabel alloc] initWithFrame:CGRectMake(16, 43, w - 32, 18)];
    sub.text = @"Admin: Hoang Hieuu";
    sub.font = [UIFont systemFontOfSize:13];
    sub.textColor = UIColor.secondaryLabelColor;
    title.textAlignment = sub.textAlignment = NSTextAlignmentCenter;

    _tabs = [[UISegmentedControl alloc] initWithItems:@[@"Chính", @"Kho Macro", @"Thông tin"]];
    _tabs.frame = CGRectMake(16, 70, w - 32, 32);
    _tabs.selectedSegmentIndex = 0;
    [_tabs addTarget:self action:@selector(reload) forControlEvents:UIControlEventValueChanged];

    _table = [[UITableView alloc] initWithFrame:CGRectMake(0, 108, w, frame.size.height - 116) style:UITableViewStylePlain];
    _table.backgroundColor = UIColor.clearColor;
    _table.dataSource = self;
    _table.delegate = self;
    for (UIView *v in @[title, sub, _tabs, _table]) [c addSubview:v];
    return self;
}
- (void)reload { [_table reloadData]; }
- (NSArray<NSString *> *)titles {
    if (_tabs.selectedSegmentIndex == 0)
        return @[@"Nhập lớp", @"Nhập nhiều QR", @"Nhập nhanh QR", @"Auto chia beat", @"Tối ưu chuyển hoá"];
    if (_tabs.selectedSegmentIndex == 1)
        return [@[@"Tạo macro"] arrayByAddingObjectsFromArray:[VDSCore.macros valueForKey:@"name"]];
    return @[@"Coder - HgHeius Developer", @"ZALO LIÊN HỆ", @"Xuất class để nối hook"];
}
- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return self.titles.count; }
- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.textLabel.text = self.titles[ip.row];
    if (_tabs.selectedSegmentIndex == 0 && ip.row == 4) {
        UISwitch *sw = [UISwitch new];
        sw.on = [NSUserDefaults.standardUserDefaults boolForKey:@"vds.boost"];
        [sw addTarget:self action:@selector(boost:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    if (_tabs.selectedSegmentIndex == 2 && ip.row == 1) {
        cell.textLabel.font = [UIFont boldSystemFontOfSize:18];
        cell.textLabel.textColor = UIColor.systemBlueColor;
    }
    return cell;
}
- (void)boost:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.on forKey:@"vds.boost"];
    [VDSCore setBoost:sw.on];
}
- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    NSInteger tab = _tabs.selectedSegmentIndex, r = ip.row;
    if (tab == 0 && r == 4) return;
    if (tab == 1) {
        if (r == 0) [VDSCore createMacro:^{ [self reload]; }];
        else { self.hidden = YES; [VDSCore runMacro:VDSCore.macros[r - 1]]; }
        return;
    }
    if (tab == 2) {
        if (r == 1) [UIApplication.sharedApplication openURL:[NSURL URLWithString:@"https://zalo.me/84966674509"] options:@{} completionHandler:nil];
        if (r == 2) {
            NSURL *u = [NSURL fileURLWithPath:VDSBridge.dumpRuntime];
            UIActivityViewController *a = [[UIActivityViewController alloc] initWithActivityItems:@[u] applicationActivities:nil];
            a.popoverPresentationController.sourceView = self;
            [VDSCore.top presentViewController:a animated:YES completion:nil];
        }
        return;
    }
    self.hidden = YES;
    if (r == 0) [VDSCore importLayers];
    if (r == 1) [VDSCore importManyQR];
    if (r == 2) [VDSCore importQuickQR];
    if (r == 3) [VDSCore autoBeat];
}
- (UISwipeActionsConfiguration *)tableView:(UITableView *)t trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)ip {
    if (_tabs.selectedSegmentIndex != 1 || ip.row == 0) return [UISwipeActionsConfiguration configurationWithActions:@[]];
    UIContextualAction *del = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Xoá"
        handler:^(UIContextualAction *a, UIView *v, void (^ok)(BOOL)) {
            [VDSCore deleteMacroAt:ip.row - 1];
            [self reload];
            ok(YES);
        }];
    return [UISwipeActionsConfiguration configurationWithActions:@[del]];
}
@end
