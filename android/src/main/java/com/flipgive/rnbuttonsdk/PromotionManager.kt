package com.flipgive.rnbuttonsdk

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.graphics.*
import android.graphics.drawable.GradientDrawable
import android.util.Log
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.*
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReadableMap
import com.usebutton.sdk.purchasepath.*

class PromotionManager(
    private val reactContext: ReactApplicationContext,
    private val promotionData: ReadableMap,
    private val onPromotionClickCallback: ((String) -> Unit)?,
    private val badgeLabel: String?,
    private val listTitle: String?,
    private val badgeFontSize: Float
) {
    
    private var promotionBadge: View? = null
    private var isPromotionBadgeVisible = true
    private var browser: com.usebutton.sdk.purchasepath.BrowserInterface? = null
    
    companion object {
        private const val TAG = "PromotionManager"
        private var pendingPromoCode: String? = null
        private var pendingPromoCodeTimestamp: Long = 0
    }
    
    fun setOnPromotionClickCallback(callback: (String) -> Unit) {
        // Callback is already set in constructor
    }
    
    fun setupPromotionsBadge(browser: com.usebutton.sdk.purchasepath.BrowserInterface) {
        Log.d(TAG, "🟢 Setting up promotions badge")
        this.browser = browser
        
        if (!hasPromotions()) {
            return
        }
        
        try {
            val promotionCount = getPromotionCount()
            
            if (promotionCount > 0) {
                val context = reactContext.currentActivity
                if (context == null) {
                    return
                }
                
                val headerActions = LinearLayout(context).apply {
                    orientation = LinearLayout.HORIZONTAL
                    gravity = android.view.Gravity.CENTER_VERTICAL
                }
                
                val promotionButton = createHeaderPromotionButton(context, promotionCount)
                headerActions.addView(promotionButton)
                
                try {
                    browser.header.setCustomActionView(headerActions)
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Failed to set custom action view", e)
                }
                
                promotionBadge = promotionButton
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error setting up promotions badge", e)
        }
    }
    
    fun showPendingPromoCodeToast() {
        pendingPromoCode?.let { promoCode ->
            val currentTime = System.currentTimeMillis()
            if (currentTime - pendingPromoCodeTimestamp < 30000) { // 30 seconds
//                showPromoCodeToast(promoCode)
                pendingPromoCode = null
                pendingPromoCodeTimestamp = 0
            }
        }
    }
    
    fun hideButton() {
        promotionBadge?.visibility = View.GONE
    }
    
    fun showButton() {
        if (isPromotionBadgeVisible) {
            promotionBadge?.visibility = View.VISIBLE
        }
    }
    
    fun updateButtonPosition() {
        
    }
    
    fun debugCheckPosition() {
        
    }
    
    fun forceHideButton() {
        isPromotionBadgeVisible = false
        hideButton()
    }
    
    fun forceShowButton() {
        isPromotionBadgeVisible = true
        showButton()
    }
    
    private fun hasPromotions(): Boolean {
        return try {
            promotionData.hasKey("promotions") && getPromotionCount() > 0
        } catch (e: Exception) {
            Log.e(TAG, "Error checking if has promotions", e)
            false
        }
    }
    
    private fun getPromotionCount(): Int {
        return try {
            val promotions = promotionData.getArray("promotions")
            promotions?.size() ?: 0
        } catch (e: Exception) {
            Log.e(TAG, "Error getting promotion count", e)
            0
        }
    }
    
    private fun createHeaderPromotionButton(context: Context, count: Int): View {
        val button = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dpToPx(4), dpToPx(2), dpToPx(4), dpToPx(2))
            
            val pillBackground = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                setColor(Color.parseColor("#F9F9FB"))
                cornerRadius = dpToPx(13).toFloat()
            }
            
            val rippleDrawable = android.graphics.drawable.RippleDrawable(
                android.content.res.ColorStateList.valueOf(Color.parseColor("#20000000")),
                pillBackground,
                null
            )
            background = rippleDrawable
            
            isClickable = true
            isFocusable = true
            
            setOnClickListener {
                showPromotionList()
            }
        }
        
        val tagIcon = createTagIconView()
        button.addView(tagIcon)
        
        val labelView = TextView(context).apply {
            text = badgeLabel ?: "Offers"
            setTextColor(Color.parseColor("#0B72AC"))
            textSize = badgeFontSize
            setTypeface(null, android.graphics.Typeface.BOLD)
            gravity = Gravity.CENTER_VERTICAL
            
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                leftMargin = dpToPx(4)
            }
            layoutParams = params
        }
        button.addView(labelView)
        
        return button
    }
    
    private fun createTagIconView(): View {
        val context = reactContext.currentActivity ?: return View(reactContext)
        
        val scaleFactor = badgeFontSize / 11f
        val scaledIconSize = dpToPx((10 * scaleFactor).toInt())
        
        val iconView = ImageView(context).apply {
            setImageDrawable(createTagIconDrawable())
            scaleType = ImageView.ScaleType.CENTER_INSIDE
            
            val params = LinearLayout.LayoutParams(
                scaledIconSize,
                scaledIconSize
            ).apply {
                gravity = Gravity.CENTER_VERTICAL
            }
            layoutParams = params
        }
        return iconView
    }
    
    private fun createTagIconDrawable(): android.graphics.drawable.Drawable {
        return object : android.graphics.drawable.Drawable() {
            private val paint = Paint().apply {
                color = Color.parseColor("#0B72AC")
                isAntiAlias = true
                style = Paint.Style.STROKE
                strokeWidth = 1.5f
                strokeCap = Paint.Cap.ROUND
                strokeJoin = Paint.Join.ROUND
            }
            
            override fun draw(canvas: Canvas) {
                val bounds = getBounds()
                val scale = minOf(bounds.width(), bounds.height()) / 24f
                
                canvas.save()
                canvas.translate(bounds.left.toFloat(), bounds.top.toFloat())
                canvas.scale(scale, scale)
                
                val path = Path().apply {
                    moveTo(7f, 3f)
                    lineTo(12f, 3f)
                    lineTo(12.586f, 3.586f)
                    lineTo(19.586f, 10.586f)
                    lineTo(19.586f, 13.414f)
                    lineTo(12.586f, 20.414f)
                    lineTo(9.758f, 20.414f)
                    lineTo(2.758f, 13.414f)
                    lineTo(3f, 12f)
                    lineTo(3f, 7f)
                    lineTo(7f, 3f)
                    close()
                }
                
                canvas.drawPath(path, paint)
                
                val holePaint = Paint().apply {
                    color = Color.parseColor("#0B72AC")
                    style = Paint.Style.FILL
                    isAntiAlias = true
                }
                canvas.drawCircle(7f, 7f, 1f, holePaint)
                
                canvas.restore()
            }
            
            override fun setAlpha(alpha: Int) {
                paint.alpha = alpha
            }
            
            override fun setColorFilter(colorFilter: ColorFilter?) {
                paint.colorFilter = colorFilter
            }
            
            override fun getOpacity(): Int = PixelFormat.TRANSLUCENT
        }
    }
    
    private fun dpToPx(dp: Int): Int {
        val context = reactContext.currentActivity ?: return dp
        val density = context.resources.displayMetrics.density
        return (dp * density).toInt()
    }
    
    
    private fun showPromotionList() {
        Log.d(TAG, "🟢 showPromotionList() called!")
        
        try {
            val activity = reactContext.currentActivity
            if (activity == null) {
                Log.e(TAG, "❌ Current activity is null in showPromotionList")
                return
            }
            
            val promotions = promotionData.getArray("promotions")
            if (promotions == null) {
                Log.e(TAG, "❌ Promotions array is null")
                return
            }
            
            val promotionDataMap = mutableMapOf<String, Any>()
            val promotionsList = mutableListOf<Map<String, Any>>()
            
            for (i in 0 until promotions.size()) {
                val promotion = promotions.getMap(i)
                promotion?.let {
                    val promotionMap = mutableMapOf<String, Any>()
                    val iterator = it.entryIterator
                    while (iterator.hasNext()) {
                        val entry = iterator.next()
                        when (val value = entry.value) {
                            is String -> promotionMap[entry.key] = value
                            is Boolean -> promotionMap[entry.key] = value
                            is Double -> promotionMap[entry.key] = value
                            is Int -> promotionMap[entry.key] = value
                            else -> promotionMap[entry.key] = value?.toString() ?: ""
                        }
                    }
                    promotionsList.add(promotionMap)
                }
            }
            promotionDataMap["promotions"] = promotionsList
            
            val promotionPairs = promotionsList.map { promotion ->
                val title = promotion["description"] as? String ?: promotion["title"] as? String ?: ""
                val id = promotion["id"] as? String ?: ""
                Pair(title, id)
            }
            
            val browserContainer = browser?.viewContainer
            if (browserContainer == null) {
                return
            }
            
            val bottomSheet = PromotionBottomSheet(
                activity,
                promotionDataMap,
                listTitle ?: "Available Promotions",
                onPromotionClick = { promotionId ->
                    // Find the promotion to get the coupon code
                    val promotion = promotionsList.find { it["id"] as? String == promotionId }
                    val couponCode = promotion?.get("couponCode") as? String
                    
                    // Show appropriate loader based on whether there's a coupon code
                    if (!couponCode.isNullOrEmpty()) {
                        GlobalLoaderManager.showCopyLoader(activity, "Copying $couponCode to clipboard...")
                    } else {
                        GlobalLoaderManager.showLoader(activity, "Loading promotion...")
                    }
                    
                    onPromotionClickCallback?.invoke(promotionId)
                    browser?.dismiss()
                },
                onClose = {}
            )
            
            val bottomSheetView = bottomSheet.createBottomSheetContent(promotionPairs, browserContainer)
            browserContainer.addView(bottomSheetView)
            
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error showing promotion list", e)
        }
    }
    
}