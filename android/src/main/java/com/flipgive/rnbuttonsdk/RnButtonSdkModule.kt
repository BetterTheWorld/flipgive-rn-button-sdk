package com.flipgive.rnbuttonsdk

import android.graphics.Color
import android.util.Log
import com.facebook.react.bridge.*
import com.facebook.react.module.annotations.ReactModule
import com.facebook.react.modules.core.DeviceEventManagerModule
import com.usebutton.sdk.Button
import com.usebutton.sdk.purchasepath.*

@ReactModule(name = RnButtonSdkModule.NAME)
class RnButtonSdkModule(reactContext: ReactApplicationContext) :
  ReactContextBaseJavaModule(reactContext) {

  private val reactContext = reactContext
  private var currentPurchasePathExtension: PurchasePathExtensionCustom? = null

  companion object {
    const val NAME = "RnButtonSdk"
    private const val TAG = "RnButtonSdkModule"
    private var isConfigured = false
  }

  override fun getName(): String {
    return NAME
  }


  @ReactMethod
  fun initializeSDK(promise: Promise) {
    try {
      if (isConfigured) {
        promise.resolve(true)
        return
      }

      // Get Button App ID from manifest
      val context = reactApplicationContext.applicationContext
      val appInfo = context.packageManager.getApplicationInfo(
        context.packageName,
        android.content.pm.PackageManager.GET_META_DATA
      )

      val buttonAppId = appInfo.metaData?.getString("com.usebutton.sdk.app_id")
        ?: appInfo.metaData?.getString("ButtonSdkAppId")

      if (buttonAppId.isNullOrEmpty()) {
        promise.reject("ConfigError", "ButtonSdkAppId not found in AndroidManifest.xml")
        return
      }

      Button.configure(context, buttonAppId)
      Log.d(TAG, "🟢 Success ButtonSdk: Configuration successful. [initializeSDK]")
      isConfigured = true
      promise.resolve(true)
    } catch (e: Exception) {
      Log.e(TAG, "Error initializing SDK", e)
      promise.reject("InitError", e.message, e)
    }
  }

  @ReactMethod
  fun startPurchasePath(options: ReadableMap, promise: Promise) {
    try {
      // Auto-configure if not already configured
      if (!isConfigured) {
        try {
          val context = reactApplicationContext.applicationContext
          val appInfo = context.packageManager.getApplicationInfo(
            context.packageName,
            android.content.pm.PackageManager.GET_META_DATA
          )

          val buttonAppId = appInfo.metaData?.getString("com.usebutton.sdk.app_id")
            ?: appInfo.metaData?.getString("ButtonSdkAppId")

          if (!buttonAppId.isNullOrEmpty()) {
            Button.configure(context, buttonAppId)
            isConfigured = true
            Log.d(TAG, "🟢 Auto-configured Button SDK")
          } else {
            promise.reject("ConfigError", "Button SDK must be configured before calling startPurchasePath. Call initializeSDK() first or add ButtonSdkAppId to AndroidManifest.xml")
            return
          }
        } catch (e: Exception) {
          Log.e(TAG, "Error auto-configuring SDK", e)
          promise.reject("ConfigError", "Failed to auto-configure Button SDK: ${e.message}")
          return
        }
      }

      val urlString = options.getString("url") ?: ""
      if (urlString.isEmpty()) {
        promise.reject("InvalidURL", "The URL provided is invalid.")
        return
      }

      Log.d(TAG, "💡 POC startPurchasePath: url: $urlString")

      val token = options.getString("token")
      token?.let {
        Log.d(TAG, "💡 POC startPurchasePath: token: $it")
      }

      val purchasePathExtension = PurchasePathExtensionCustom(reactContext, options)
      currentPurchasePathExtension = purchasePathExtension

      purchasePathExtension.setPromotionClickCallback { promotionId ->
        Log.d(TAG, "💡 POC Promotion clicked: $promotionId")

        val params = Arguments.createMap().apply {
          putString("promotionId", promotionId)
          putBoolean("closeOnPromotionClick", purchasePathExtension.closeOnPromotionClick)
        }

        sendEvent("onPromotionClick", params)
      }

      val request = PurchasePathRequest(urlString).apply {
        token?.let { this.pubRef = it }
      }

      Button.purchasePath().fetch(request, object : PurchasePathListener {
        override fun onComplete(purchasePath: PurchasePath?, throwable: Throwable?) {
          if (throwable != null) {
            Log.e(TAG, "Purchase path fetch failed", throwable)
            promise.reject("FetchError", throwable.message, throwable)
          } else if (purchasePath != null) {
            try {
              Button.purchasePath().extension = purchasePathExtension
              val currentActivity = reactContext.currentActivity
              if (currentActivity != null) {
                purchasePath.start(currentActivity)
                promise.resolve(null)
              } else {
                promise.reject("ActivityError", "Current activity is null")
              }
            } catch (e: Exception) {
              Log.e(TAG, "Error starting purchase path", e)
              promise.reject("StartError", e.message, e)
            }
          } else {
            promise.reject("UnknownError", "Purchase path is null")
          }
        }
      })
    } catch (e: Exception) {
      Log.e(TAG, "Error starting purchase path", e)
      promise.reject("StartError", e.message, e)
    }
  }

  @ReactMethod
  fun clearAllData() {
    try {
      Log.d(TAG, "🟢 ButtonSDK clearAllData")
      Button.clearAllData()
    } catch (e: Exception) {
      Log.e(TAG, "Error clearing all data", e)
    }
  }

  @ReactMethod
  fun setIdentifier(identifier: String) {
    try {
      Log.d(TAG, "🟢 ButtonSDK setIdentifier: $identifier")
      Button.user().setIdentifier(identifier)
    } catch (e: Exception) {
      Log.e(TAG, "Error setting identifier", e)
    }
  }

  @ReactMethod
  fun closePurchasePath() {
    try {
      Log.d(TAG, "🟢 ButtonSDK closePurchasePath")
      // Implementation depends on Button SDK capabilities
    } catch (e: Exception) {
      Log.e(TAG, "Error closing purchase path", e)
    }
  }

  private fun sendEvent(eventName: String, params: WritableMap?) {
    reactContext
      .getJSModule(DeviceEventManagerModule.RCTDeviceEventEmitter::class.java)
      .emit(eventName, params)
  }

  // Add a listener for activity lifecycle events
  override fun onCatalystInstanceDestroy() {
    super.onCatalystInstanceDestroy()
    currentPurchasePathExtension = null
  }
}

// Custom Purchase Path Extension
class PurchasePathExtensionCustom(
    private val reactContext: ReactApplicationContext,
    private val options: ReadableMap
) : PurchasePathExtension {

    private var headerTitle: String? = null
    private var headerSubtitle: String? = null
    private var headerTitleColor: Int? = null
    private var headerSubtitleColor: Int? = null
    private var headerBackgroundColor: Int? = null
    private var headerTintColor: Int? = null
    private var footerBackgroundColor: Int? = null
    private var footerTintColor: Int? = null

    private var exitConfirmationEnabled: Boolean = false
    private var exitConfirmationTitle: String? = null
    private var exitConfirmationMessage: String? = null
    private var stayButtonLabel: String? = null
    private var leaveButtonLabel: String? = null

    private var promotionManager: PromotionManager? = null
    var closeOnPromotionClick: Boolean = true

    private var promotionBadgeLabel: String? = null
    private var promotionListTitle: String? = null
    private var promotionBadgeFontSize: Float = 11.0f

    private var promotionClickCallback: ((String) -> Unit)? = null

    companion object {
        private const val TAG = "PurchasePathExtensionCustom"
    }

    init {
        // Parse options
        headerTitle = if (options.hasKey("headerTitle")) options.getString("headerTitle") else null
        headerSubtitle = if (options.hasKey("headerSubtitle")) options.getString("headerSubtitle") else null

        Log.d(TAG, "🔍 DEBUG: Received color options:")
        Log.d(TAG, "  headerTitleColor: ${if (options.hasKey("headerTitleColor")) options.getString("headerTitleColor") else "null"}")
        Log.d(TAG, "  headerSubtitleColor: ${if (options.hasKey("headerSubtitleColor")) options.getString("headerSubtitleColor") else "null"}")
        Log.d(TAG, "  headerBackgroundColor: ${if (options.hasKey("headerBackgroundColor")) options.getString("headerBackgroundColor") else "null"}")
        Log.d(TAG, "  headerTintColor: ${if (options.hasKey("headerTintColor")) options.getString("headerTintColor") else "null"}")
        Log.d(TAG, "  footerBackgroundColor: ${if (options.hasKey("footerBackgroundColor")) options.getString("footerBackgroundColor") else "null"}")
        Log.d(TAG, "  footerTintColor: ${if (options.hasKey("footerTintColor")) options.getString("footerTintColor") else "null"}")

        // Parse colors
        headerTitleColor = parseColor(if (options.hasKey("headerTitleColor")) options.getString("headerTitleColor") else null)
        headerSubtitleColor = parseColor(if (options.hasKey("headerSubtitleColor")) options.getString("headerSubtitleColor") else null)
        headerBackgroundColor = parseColor(if (options.hasKey("headerBackgroundColor")) options.getString("headerBackgroundColor") else null)
        headerTintColor = parseColor(if (options.hasKey("headerTintColor")) options.getString("headerTintColor") else null)
        footerBackgroundColor = parseColor(if (options.hasKey("footerBackgroundColor")) options.getString("footerBackgroundColor") else null)
        footerTintColor = parseColor(if (options.hasKey("footerTintColor")) options.getString("footerTintColor") else null)

        // Parse exit confirmation
        if (options.hasKey("exitConfirmation")) {
            val exitConfirmation = options.getMap("exitConfirmation")
            exitConfirmation?.let {
                exitConfirmationEnabled = it.getBoolean("enabled") ?: false
                exitConfirmationTitle = it.getString("title")
                exitConfirmationMessage = it.getString("message")
                stayButtonLabel = it.getString("stayButtonLabel")
                leaveButtonLabel = it.getString("leaveButtonLabel")
            }
        }

        closeOnPromotionClick = if (options.hasKey("closeOnPromotionClick")) options.getBoolean("closeOnPromotionClick") else true

        // Parse promotion options
        promotionBadgeLabel = if (options.hasKey("promotionBadgeLabel")) options.getString("promotionBadgeLabel") else null
        promotionListTitle = if (options.hasKey("promotionListTitle")) options.getString("promotionListTitle") else null
        promotionBadgeFontSize = if (options.hasKey("promotionBadgeFontSize")) options.getDouble("promotionBadgeFontSize").toFloat() else 11.0f

        // Setup promotion manager if promotion data exists
        if (options.hasKey("promotionData")) {
            val promotionData = options.getMap("promotionData")
            promotionData?.let {
                promotionManager = PromotionManager(
                    reactContext,
                    it,
                    { promotionId -> promotionClickCallback?.invoke(promotionId) },
                    promotionBadgeLabel,
                    promotionListTitle,
                    promotionBadgeFontSize
                )
            }
        }
    }

    fun setPromotionClickCallback(callback: (String) -> Unit) {
        promotionClickCallback = callback
        promotionManager?.setOnPromotionClickCallback(callback)
    }

    override fun onInitialized(browser: BrowserInterface) {
        Log.d(TAG, "🟢 ButtonSDK onInitialized")

        // Apply custom styling
        headerTitle?.let { browser.header.title.text = it }
        headerSubtitle?.let { browser.header.subtitle.text = it }

        Log.d(TAG, "🔍 DEBUG: Setting header colors:")
        Log.d(TAG, "  headerTitleColor: $headerTitleColor")
        Log.d(TAG, "  headerSubtitleColor: $headerSubtitleColor")
        Log.d(TAG, "  headerBackgroundColor: $headerBackgroundColor")
        Log.d(TAG, "  headerTintColor: $headerTintColor")
        Log.d(TAG, "  footerBackgroundColor: $footerBackgroundColor")
        Log.d(TAG, "  footerTintColor: $footerTintColor")

        headerTitleColor?.let { browser.header.title.color = it }
        headerSubtitleColor?.let { browser.header.subtitle.color = it }
        headerBackgroundColor?.let { browser.header.backgroundColor = it }
        headerTintColor?.let { browser.header.tintColor = it }
        footerBackgroundColor?.let { browser.footer.backgroundColor = it }
        footerTintColor?.let { browser.footer.tintColor = it }

        // Setup promotions
        promotionManager?.setupPromotionsBadge(browser)

        // Hide global loader first
        GlobalLoaderManager.hideLoader()

        // Show pending promo code toast if available (appears after loader is hidden)
        promotionManager?.showPendingPromoCodeToast()
    }

    override fun onStartNavigate(browser: BrowserInterface) {
        Log.d(TAG, "🟢 ButtonSDK onStartNavigate")
    }

    override fun onPageNavigate(browser: BrowserInterface, page: BrowserPage) {
        Log.d(TAG, "🟢 ButtonSDK onPageNavigate - URL loaded")
    }

    override fun onProductNavigate(browser: BrowserInterface, page: ProductPage) {
        Log.d(TAG, "🟢 ButtonSDK onProductNavigate - URL loaded")
    }

    override fun onPurchaseNavigate(browser: BrowserInterface, page: PurchasePage) {
        Log.d(TAG, "🟢 ButtonSDK onPurchaseNavigate - URL loaded")
    }

    override fun onClosed() {
        Log.d(TAG, "🟢 ButtonSDK onClosed")
    }

    override fun onShouldClose(browser: BrowserInterface): Boolean {
        Log.d(TAG, "🟢 ButtonSDK onShouldClose called, exitConfirmationEnabled: $exitConfirmationEnabled")

        if (exitConfirmationEnabled) {
            Log.d(TAG, "🔍 DEBUG: About to call showExitConfirmationAlert")
            showExitConfirmationAlert(browser)
            Log.d(TAG, "🔍 DEBUG: showExitConfirmationAlert called, returning false")
            return false
        }
        Log.d(TAG, "🔍 DEBUG: exitConfirmation disabled, returning true")
        return true
    }

    private fun showExitConfirmationAlert(browser: BrowserInterface) {
        Log.d(TAG, "🔍 DEBUG: showExitConfirmationAlert method called")

        val context = reactContext.currentActivity ?: return

        ConfirmationDialog.show(
            context,
            browser,
            exitConfirmationTitle ?: "Exit Confirmation",
            exitConfirmationMessage ?: "Are you sure you want to leave?",
            stayButtonLabel ?: "Stay",
            leaveButtonLabel ?: "Leave"
        ) { shouldLeave ->
            Log.d(TAG, "🔍 DEBUG: Alert completion called with shouldLeave: $shouldLeave")
            if (shouldLeave) {
                browser.dismiss()
            }
        }
    }

    private fun parseColor(colorString: String?): Int? {
        return try {
            colorString?.let {
                if (it.startsWith("#")) {
                    Color.parseColor(it)
                } else {
                    null
                }
            }
        } catch (e: Exception) {
            Log.w(TAG, "Failed to parse color: $colorString", e)
            null
        }
    }
}
