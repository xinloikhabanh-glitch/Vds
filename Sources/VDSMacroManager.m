#import "VDSMacroManager.h"

static NSString * const kMacrosKey = @"VDSTool_Macros";

@implementation VDSMacroManager

+ (instancetype)shared {
    static VDSMacroManager *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[VDSMacroManager alloc] init];
    });
    return instance;
}

- (NSArray<NSDictionary *> *)allMacros {
    NSArray *arr = [[NSUserDefaults standardUserDefaults] arrayForKey:kMacrosKey];
    return arr ?: @[];
}

- (void)addMacroWithName:(NSString *)name type:(NSString *)type qrData:(NSArray *)qrData {
    NSMutableArray *macros = [[self allMacros] mutableCopy];
    NSDictionary *macro = @{
        @"name": name ?: @"Macro mới",
        @"type": type ?: @"multi",
        @"qrData": qrData ?: @[],
        @"created": @([[NSDate date] timeIntervalSince1970])
    };
    [macros addObject:macro];
    [[NSUserDefaults standardUserDefaults] setObject:macros forKey:kMacrosKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)removeMacroAtIndex:(NSInteger)index {
    NSMutableArray *macros = [[self allMacros] mutableCopy];
    if (index >= 0 && index < macros.count) {
        [macros removeObjectAtIndex:index];
        [[NSUserDefaults standardUserDefaults] setObject:macros forKey:kMacrosKey];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (void)clearAll {
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:kMacrosKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
