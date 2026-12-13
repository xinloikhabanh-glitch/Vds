#import "VDSMenuView.h"
#import "VDSMacroManager.h"

@interface VDSMenuView () <UIScrollViewDelegate>
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIView *contentContainer;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIStackView *mainStack;
@property (nonatomic, strong) UISwitch *optimizeSwitch;
@property (nonatomic, strong) UIStackView *macroStack;
@property (nonatomic, strong) NSMutableArray<UIView *> *macroRows;
@end

@implementation VDSMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.macroRows = [NSMutableArray array];
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor clearColor];
    self.layer.cornerRadius = 28;
    self.clipsToBounds = YES;

    // Liquid Glass effect (ultra thin + vibrancy)
    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
    self.blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
    self.blurView.frame = self.bounds;
    self.blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:self.blurView];

    // Extra glass overlay for liquid feel
    UIView *glassOverlay = [[UIView alloc] initWithFrame:self.bounds];
    glassOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    glassOverlay.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.08];
    glassOverlay.layer.cornerRadius = 28;
    [self.blurView.contentView addSubview:glassOverlay];

    // Border glow
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.25].CGColor;

    // Content container
    self.contentContainer = [[UIView alloc] init];
    self.contentContainer.translatesAutoresizingMaskIntoConstraints = NO;
    [self.blurView.contentView addSubview:self.contentContainer];

    [NSLayoutConstraint activateConstraints:@[
        [self.contentContainer.topAnchor constraintEqualToAnchor:self.blurView.contentView.topAnchor constant:20],
        [self.contentContainer.leadingAnchor constraintEqualToAnchor:self.blurView.contentView.leadingAnchor constant:16],
        [self.contentContainer.trailingAnchor constraintEqualToAnchor:self.blurView.contentView.trailingAnchor constant:-16],
        [self.contentContainer.bottomAnchor constraintEqualToAnchor:self.blurView.contentView.bottomAnchor constant:-20]
    ]];

    // Title
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"VDS Tool Version Pro";
    self.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentContainer addSubview:self.titleLabel];

    // Subtitle
    self.subtitleLabel = [[UILabel alloc] init];
    self.subtitleLabel.text = @"Admin: Hoang Hieuu";
    self.subtitleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    self.subtitleLabel.textColor = [[UIColor whiteColor] colorWithAlphaComponent:0.7];
    self.subtitleLabel.textAlignment = NSTextAlignmentCenter;
    self.subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentContainer addSubview:self.subtitleLabel];

    // Scroll
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    [self.contentContainer addSubview:self.scrollView];

    self.mainStack = [[UIStackView alloc] init];
    self.mainStack.axis = UILayoutConstraintAxisVertical;
    self.mainStack.spacing = 12;
    self.mainStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.scrollView addSubview:self.mainStack];

    [NSLayoutConstraint activateConstraints:@[
        [self.titleLabel.topAnchor constraintEqualToAnchor:self.contentContainer.topAnchor],
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.contentContainer.leadingAnchor],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.contentContainer.trailingAnchor],

        [self.subtitleLabel.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:4],
        [self.subtitleLabel.leadingAnchor constraintEqualToAnchor:self.contentContainer.leadingAnchor],
        [self.subtitleLabel.trailingAnchor constraintEqualToAnchor:self.contentContainer.trailingAnchor],

        [self.scrollView.topAnchor constraintEqualToAnchor:self.subtitleLabel.bottomAnchor constant:16],
        [self.scrollView.leadingAnchor constraintEqualToAnchor:self.contentContainer.leadingAnchor],
        [self.scrollView.trailingAnchor constraintEqualToAnchor:self.contentContainer.trailingAnchor],
        [self.scrollView.bottomAnchor constraintEqualToAnchor:self.contentContainer.bottomAnchor],

        [self.mainStack.topAnchor constraintEqualToAnchor:self.scrollView.topAnchor],
        [self.mainStack.leadingAnchor constraintEqualToAnchor:self.scrollView.leadingAnchor],
        [self.mainStack.trailingAnchor constraintEqualToAnchor:self.scrollView.trailingAnchor],
        [self.mainStack.bottomAnchor constraintEqualToAnchor:self.scrollView.bottomAnchor],
        [self.mainStack.widthAnchor constraintEqualToAnchor:self.scrollView.widthAnchor]
    ]];

    // === CHÍNH ===
    [self addSectionHeader:@"Chính"];

    [self addActionButton:@"Nhập Lớp" action:@selector(onImportLayer)];
    [self addActionButton:@"Nhập Nhiều QR" action:@selector(onImportMultiQR)];
    [self addActionButton:@"Nhập Nhanh QR" action:@selector(onImportQuickQR)];
    [self addActionButton:@"Auto Chia Beat" action:@selector(onAutoBeat)];
    [self addActionButton:@"Kho Macro" action:@selector(onCreateMacro) isPrimary:YES];
    [self addActionButton:@"🔍 Quét & Xuất Hook" action:@selector(onDumpHooks) isPrimary:YES];

    // Macro list container
    self.macroStack = [[UIStackView alloc] init];
    self.macroStack.axis = UILayoutConstraintAxisVertical;
    self.macroStack.spacing = 8;
    [self.mainStack addArrangedSubview:self.macroStack];

    // Optimize Toggle
    UIView *optimizeRow = [self createToggleRow:@"Tối Ưu Chuyển Hóa" 
                                         detail:@"Ép Neural Engine + Metal + P-Cores"
                                       selector:@selector(onOptimizeChanged:)];
    [self.mainStack addArrangedSubview:optimizeRow];

    // === THÔNG TIN ===
    [self addSectionHeader:@"Thông Tin"];

    UILabel *coderLabel = [[UILabel alloc] init];
    coderLabel.text = @"Coder - HgHeius Developer";
    coderLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    coderLabel.textColor = [[UIColor whiteColor] colorWithAlphaComponent:0.85];
    coderLabel.textAlignment = NSTextAlignmentCenter;
    [self.mainStack addArrangedSubview:coderLabel];

    // Zalo button
    UIButton *zaloBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [zaloBtn setTitle:@"ZALO LIÊN HỆ" forState:UIControlStateNormal];
    zaloBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    [zaloBtn setTitleColor:[UIColor colorWithRed:0.0 green:0.7 blue:1.0 alpha:1.0] forState:UIControlStateNormal];
    zaloBtn.backgroundColor = [[UIColor colorWithRed:0.0 green:0.5 blue:0.9 alpha:1.0] colorWithAlphaComponent:0.25];
    zaloBtn.layer.cornerRadius = 14;
    zaloBtn.contentEdgeInsets = UIEdgeInsetsMake(12, 16, 12, 16);
    [zaloBtn addTarget:self action:@selector(onZalo) forControlEvents:UIControlEventTouchUpInside];
    [self.mainStack addArrangedSubview:zaloBtn];

    [self reloadMacros];
}

#pragma mark - Helpers

- (void)addSectionHeader:(NSString *)title {
    UILabel *header = [[UILabel alloc] init];
    header.text = title;
    header.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    header.textColor = [[UIColor whiteColor] colorWithAlphaComponent:0.5];
    header.textAlignment = NSTextAlignmentLeft;
    [self.mainStack addArrangedSubview:header];
}

- (void)addActionButton:(NSString *)title action:(SEL)action {
    [self addActionButton:title action:action isPrimary:NO];
}

- (void)addActionButton:(NSString *)title action:(SEL)action isPrimary:(BOOL)primary {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:title forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    
    if (primary) {
        btn.backgroundColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.35];
    } else {
        btn.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.12];
    }
    
    btn.layer.cornerRadius = 16;
    btn.layer.borderWidth = 0.5;
    btn.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.2].CGColor;
    btn.contentEdgeInsets = UIEdgeInsetsMake(14, 16, 14, 16);
    [btn addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    
    // Rounded look
    btn.clipsToBounds = YES;
    
    [self.mainStack addArrangedSubview:btn];
}

- (UIView *)createToggleRow:(NSString *)title detail:(NSString *)detail selector:(SEL)sel {
    UIView *row = [[UIView alloc] init];
    row.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.1];
    row.layer.cornerRadius = 16;
    row.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *titleL = [[UILabel alloc] init];
    titleL.text = title;
    titleL.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    titleL.textColor = [UIColor whiteColor];
    titleL.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *detailL = [[UILabel alloc] init];
    detailL.text = detail;
    detailL.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
    detailL.textColor = [[UIColor whiteColor] colorWithAlphaComponent:0.55];
    detailL.numberOfLines = 2;
    detailL.translatesAutoresizingMaskIntoConstraints = NO;

    self.optimizeSwitch = [[UISwitch alloc] init];
    self.optimizeSwitch.onTintColor = [UIColor systemGreenColor];
    self.optimizeSwitch.translatesAutoresizingMaskIntoConstraints = NO;
    [self.optimizeSwitch addTarget:self action:sel forControlEvents:UIControlEventValueChanged];

    [row addSubview:titleL];
    [row addSubview:detailL];
    [row addSubview:self.optimizeSwitch];

    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintGreaterThanOrEqualToConstant:64],
        [titleL.topAnchor constraintEqualToAnchor:row.topAnchor constant:12],
        [titleL.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:14],
        [titleL.trailingAnchor constraintLessThanOrEqualToAnchor:self.optimizeSwitch.leadingAnchor constant:-8],

        [detailL.topAnchor constraintEqualToAnchor:titleL.bottomAnchor constant:2],
        [detailL.leadingAnchor constraintEqualToAnchor:titleL.leadingAnchor],
        [detailL.trailingAnchor constraintEqualToAnchor:titleL.trailingAnchor],
        [detailL.bottomAnchor constraintEqualToAnchor:row.bottomAnchor constant:-12],

        [self.optimizeSwitch.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [self.optimizeSwitch.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-14]
    ]];

    return row;
}

#pragma mark - Macro

- (void)reloadMacros {
    for (UIView *v in self.macroRows) {
        [v removeFromSuperview];
    }
    [self.macroRows removeAllObjects];

    NSArray *macros = [[VDSMacroManager shared] allMacros];
    for (NSInteger i = 0; i < macros.count; i++) {
        NSDictionary *m = macros[i];
        UIView *row = [self createMacroRow:m index:i];
        [self.macroStack addArrangedSubview:row];
        [self.macroRows addObject:row];
    }
}

- (UIView *)createMacroRow:(NSDictionary *)macro index:(NSInteger)index {
    UIView *row = [[UIView alloc] init];
    row.backgroundColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.25];
    row.layer.cornerRadius = 12;
    row.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *nameL = [[UILabel alloc] init];
    nameL.text = macro[@"name"] ?: @"Macro";
    nameL.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    nameL.textColor = [UIColor whiteColor];
    nameL.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *typeL = [[UILabel alloc] init];
    typeL.text = [macro[@"type"] isEqualToString:@"quick"] ? @"Nhập Nhanh QR" : @"Nhập Nhiều QR";
    typeL.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
    typeL.textColor = [[UIColor whiteColor] colorWithAlphaComponent:0.6];
    typeL.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *runBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [runBtn setTitle:@"Chạy" forState:UIControlStateNormal];
    runBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [runBtn setTitleColor:[UIColor systemGreenColor] forState:UIControlStateNormal];
    runBtn.tag = index;
    [runBtn addTarget:self action:@selector(onRunMacro:) forControlEvents:UIControlEventTouchUpInside];
    runBtn.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *delBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [delBtn setTitle:@"Xóa" forState:UIControlStateNormal];
    delBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    [delBtn setTitleColor:[UIColor systemRedColor] forState:UIControlStateNormal];
    delBtn.tag = index;
    [delBtn addTarget:self action:@selector(onDeleteMacro:) forControlEvents:UIControlEventTouchUpInside];
    delBtn.translatesAutoresizingMaskIntoConstraints = NO;

    [row addSubview:nameL];
    [row addSubview:typeL];
    [row addSubview:runBtn];
    [row addSubview:delBtn];

    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:52],
        [nameL.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:12],
        [nameL.topAnchor constraintEqualToAnchor:row.topAnchor constant:8],
        [typeL.leadingAnchor constraintEqualToAnchor:nameL.leadingAnchor],
        [typeL.topAnchor constraintEqualToAnchor:nameL.bottomAnchor constant:2],

        [delBtn.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-10],
        [delBtn.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [runBtn.trailingAnchor constraintEqualToAnchor:delBtn.leadingAnchor constant:-12],
        [runBtn.centerYAnchor constraintEqualToAnchor:row.centerYAnchor]
    ]];

    return row;
}

#pragma mark - Actions

- (void)onImportLayer {
    if ([self.delegate respondsToSelector:@selector(menuDidSelectImportLayer)]) {
        [self.delegate menuDidSelectImportLayer];
    }
}

- (void)onImportMultiQR {
    if ([self.delegate respondsToSelector:@selector(menuDidSelectImportMultiQR)]) {
        [self.delegate menuDidSelectImportMultiQR];
    }
}

- (void)onImportQuickQR {
    if ([self.delegate respondsToSelector:@selector(menuDidSelectImportQuickQR)]) {
        [self.delegate menuDidSelectImportQuickQR];
    }
}

- (void)onAutoBeat {
    if ([self.delegate respondsToSelector:@selector(menuDidSelectAutoBeat)]) {
        [self.delegate menuDidSelectAutoBeat];
    }
}

- (void)onCreateMacro {
    if ([self.delegate respondsToSelector:@selector(menuDidSelectCreateMacro)]) {
        [self.delegate menuDidSelectCreateMacro];
    }
}

- (void)onDumpHooks {
    if ([self.delegate respondsToSelector:@selector(menuDidSelectDumpHooks)]) {
        [self.delegate menuDidSelectDumpHooks];
    }
}

- (void)onRunMacro:(UIButton *)sender {
    NSArray *macros = [[VDSMacroManager shared] allMacros];
    if (sender.tag < macros.count) {
        if ([self.delegate respondsToSelector:@selector(menuDidSelectMacro:)]) {
            [self.delegate menuDidSelectMacro:macros[sender.tag]];
        }
    }
}

- (void)onDeleteMacro:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(menuDidDeleteMacroAtIndex:)]) {
        [self.delegate menuDidDeleteMacroAtIndex:sender.tag];
    }
    [self reloadMacros];
}

- (void)onOptimizeChanged:(UISwitch *)sw {
    self.optimizeEnabled = sw.isOn;
    if ([self.delegate respondsToSelector:@selector(menuDidToggleOptimize:)]) {
        [self.delegate menuDidToggleOptimize:sw.isOn];
    }
}

- (void)onZalo {
    if ([self.delegate respondsToSelector:@selector(menuDidTapZalo)]) {
        [self.delegate menuDidTapZalo];
    }
}

- (void)show {
    self.alpha = 0;
    self.transform = CGAffineTransformMakeScale(0.9, 0.9);
    [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0.5 options:0 animations:^{
        self.alpha = 1;
        self.transform = CGAffineTransformIdentity;
    } completion:nil];
}

- (void)hide {
    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 0;
        self.transform = CGAffineTransformMakeScale(0.9, 0.9);
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

- (void)setOptimizeEnabled:(BOOL)optimizeEnabled {
    _optimizeEnabled = optimizeEnabled;
    self.optimizeSwitch.on = optimizeEnabled;
}

@end
