#import "LoginManager.h"
#import <SystemConfiguration/SystemConfiguration.h>
#import <netinet/in.h>

@implementation LoginManager

+ (instancetype)sharedManager {
  static LoginManager *sharedManager = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    sharedManager = [[self alloc] init];
  });
  return sharedManager;
}

- (void)loginWithCompletion:(void (^)(BOOL, NSError *_Nullable))completion {
  // Simulate network delay and OAuth 2.0 authentication
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
      dispatch_get_main_queue(), ^{
        // Mock successful login
        // Generate a mock token
        NSString *token = [[NSUUID UUID] UUIDString];
        [[NSUserDefaults standardUserDefaults] setObject:token
                                                  forKey:@"AuthToken"];
        [[NSUserDefaults standardUserDefaults] synchronize];

        if (completion) {
          completion(YES, nil);
        }
      });
}

- (void)silentAuthenticateWithCompletion:(void (^)(BOOL, BOOL))completion {
  // Check network reachability first
  if (![self isNetworkReachable]) {
    // If network not reachable, do force logout as per requirement
    [self logout];
    if (completion) {
      completion(NO, NO); // Success: NO, Reachable: NO
    }
    return;
  }

  NSString *token =
      [[NSUserDefaults standardUserDefaults] objectForKey:@"AuthToken"];

  if (token) {
    // Token exists, assume valid for silent auth mock
    if (completion) {
      completion(YES, YES);
    }
  } else {
    if (completion) {
      completion(NO, YES); // Not logged in, but network reachable
    }
  }
}

- (void)logout {
  [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"AuthToken"];
  [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)isLoggedIn {
  return
      [[NSUserDefaults standardUserDefaults] objectForKey:@"AuthToken"] != nil;
}

#pragma mark - Reachability

- (BOOL)isNetworkReachable {
  struct sockaddr_in zeroAddress;
  bzero(&zeroAddress, sizeof(zeroAddress));
  zeroAddress.sin_len = sizeof(zeroAddress);
  zeroAddress.sin_family = AF_INET;

  SCNetworkReachabilityRef defaultRouteReachability =
      SCNetworkReachabilityCreateWithAddress(NULL,
                                             (struct sockaddr *)&zeroAddress);
  SCNetworkReachabilityFlags flags;

  BOOL didRetrieveFlags =
      SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags);
  CFRelease(defaultRouteReachability);

  if (!didRetrieveFlags) {
    return NO;
  }

  BOOL isReachable = ((flags & kSCNetworkFlagsReachable) != 0);
  BOOL needsConnection = ((flags & kSCNetworkFlagsConnectionRequired) != 0);

  return (isReachable && !needsConnection);
}

@end
