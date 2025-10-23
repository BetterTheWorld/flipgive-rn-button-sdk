import Foundation
import React
import Button

@objc(RnButtonSdk)
class RnButtonSdk: RCTEventEmitter {
    
    private var currentPurchasePathExtension: PurchasePathExtensionCustom?
    private static var isConfigured = false
    
    override init() {
        super.init()
    }
    
    @objc
    override static func requiresMainQueueSetup() -> Bool {
        return true
    }
    
    override func supportedEvents() -> [String]! {
        return ["onPromotionClick"]
    }
    
    @objc
    func initializeSDK(_ resolve: @escaping RCTPromiseResolveBlock, 
                      withRejecter reject: @escaping RCTPromiseRejectBlock) {
        
        if RnButtonSdk.isConfigured {
            resolve(true)
            return
        }
        
        guard let buttonAppID = Bundle.main.object(forInfoDictionaryKey: "ButtonSdkAppId") as? String else {
            reject("ConfigError", "ButtonSdkAppId not found in Info.plist", nil)
            return
        }
        
        Button.configure(applicationId: buttonAppID) { error in
            if let error = error {
                reject("InitError", error.localizedDescription, error)
            } else {
                print("🟢 Success ButtonSdk: Configuration successful. [initializeSDK]")
                RnButtonSdk.isConfigured = true
                resolve(true)
            }
        }
    }
    
    @objc
    func startPurchasePath(_ options: NSDictionary,
                          withResolver resolve: @escaping RCTPromiseResolveBlock,
                          withRejecter reject: @escaping RCTPromiseRejectBlock) {
        
        guard RnButtonSdk.isConfigured else {
            reject("SDKNotConfigured", "Button SDK must be configured before calling startPurchasePath", nil)
            return
        }
        
        guard let urlString = options["url"] as? String,
              let url = URL(string: urlString) else {
            reject("InvalidURL", "The URL provided is invalid.", nil)
            return
        }
        
        print("💡 POC startPurchasePath: url: \(url)")
        
        if let token = options["token"] as? String {
            print("💡 POC startPurchasePath: token: \(token)")
        }
        
        let purchasePathExtension = PurchasePathExtensionCustom(options: options)
        self.currentPurchasePathExtension = purchasePathExtension
        
        purchasePathExtension.setPromotionClickCallback { [weak self] promotionId, browser in
            print("💡 POC Promotion clicked: \(promotionId)")
            
            self?.sendEvent(withName: "onPromotionClick", body: [
                "promotionId": promotionId,
                "closeOnPromotionClick": purchasePathExtension.closeOnPromotionClick
            ])
        }
        
        Button.purchasePath.extension = purchasePathExtension
        let request = PurchasePathRequest(url: url)
        
        if let token = options["token"] as? String {
            request.pubRef = token
        }
        
        Button.purchasePath.fetch(request: request) { purchasePath, error in
            if let error = error {
                reject("FetchError", error.localizedDescription, error)
            } else {
                purchasePath?.start()
                resolve(nil)
            }
        }
    }
    
    @objc
    func clearAllData() {
        print("🟢 ButtonSDK clearAllData")
        Button.clearAllData()
    }
    
    @objc
    func setIdentifier(_ identifier: String) {
        print("🟢 ButtonSDK setIdentifier: \(identifier)")
        Button.user.setIdentifier(identifier)
    }
    
    @objc
    func closePurchasePath() {
        print("🟢 ButtonSDK closePurchasePath")
    }
}