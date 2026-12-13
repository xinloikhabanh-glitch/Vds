#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface VDSMacroManager : NSObject

+ (instancetype)shared;

- (NSArray<NSDictionary *> *)allMacros;
- (void)addMacroWithName:(NSString *)name type:(NSString *)type qrData:(NSArray *)qrData;
- (void)removeMacroAtIndex:(NSInteger)index;
- (void)clearAll;

@end

NS_ASSUME_NONNULL_END
