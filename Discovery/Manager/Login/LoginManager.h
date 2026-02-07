#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface LoginManager : NSObject

+ (instancetype)sharedManager;

- (void)loginWithCompletion:(void (^)(BOOL success,
                                      NSError *_Nullable error))completion;
- (void)silentAuthenticateWithCompletion:
    (void (^)(BOOL success, BOOL isNetworkReachable))completion;
- (void)logout;
- (BOOL)isLoggedIn;

@end

NS_ASSUME_NONNULL_END
