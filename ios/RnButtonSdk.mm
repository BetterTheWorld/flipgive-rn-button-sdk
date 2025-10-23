#import <React/RCTBridgeModule.h>
#import <React/RCTEventEmitter.h>
#import <React/RCTLog.h>

@interface RCT_EXTERN_MODULE(RnButtonSdk, RCTEventEmitter)

RCT_EXTERN_METHOD(initializeSDK:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(startPurchasePath:(NSDictionary *)options
                  withResolver:(RCTPromiseResolveBlock)resolve
                  withRejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(clearAllData)

RCT_EXTERN_METHOD(setIdentifier:(NSString *)identifier)

RCT_EXTERN_METHOD(closePurchasePath)

@end
