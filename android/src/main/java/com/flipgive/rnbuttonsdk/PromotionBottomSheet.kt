package com.flipgive.rnbuttonsdk

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.graphics.Color
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.RelativeLayout
import android.widget.ScrollView
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.*
import java.util.concurrent.TimeUnit

class PromotionBottomSheet(
    private val context: Context,
    private val promotionData: Map<String, Any>?,
    private val listTitle: String,
    private val onPromotionClick: (String) -> Unit,
    private val onClose: () -> Unit
) {
    
    fun createBottomSheetContent(promotions: List<Pair<String, String>>, container: ViewGroup): View {
        val rootView = RelativeLayout(context).apply {
            layoutParams = RelativeLayout.LayoutParams(
                RelativeLayout.LayoutParams.MATCH_PARENT,
                RelativeLayout.LayoutParams.MATCH_PARENT
            )
            setBackgroundColor(Color.parseColor("#80000000"))
        }
        
        val sheetContainer = LinearLayout(context).apply {
            id = View.generateViewId()
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.WHITE)
            setPadding(
                (24 * context.resources.displayMetrics.density).toInt(),
                (16 * context.resources.displayMetrics.density).toInt(),
                (24 * context.resources.displayMetrics.density).toInt(),
                (24 * context.resources.displayMetrics.density).toInt()
            )
            
            val drawable = android.graphics.drawable.GradientDrawable().apply {
                setColor(Color.WHITE)
                cornerRadius = 16f * context.resources.displayMetrics.density
                setStroke(1, Color.parseColor("#E5E7EB"))
            }
            background = drawable
            
            layoutParams = RelativeLayout.LayoutParams(
                RelativeLayout.LayoutParams.MATCH_PARENT,
                RelativeLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                addRule(RelativeLayout.ALIGN_PARENT_BOTTOM)
                topMargin = (context.resources.displayMetrics.heightPixels * 0.3).toInt()
            }
        }
        
        val handleBar = View(context).apply {
            setBackgroundColor(Color.parseColor("#C0C0C0"))
            val drawable = android.graphics.drawable.GradientDrawable().apply {
                setColor(Color.parseColor("#C0C0C0"))
                cornerRadius = 2f * context.resources.displayMetrics.density
            }
            background = drawable
            layoutParams = LinearLayout.LayoutParams(
                (40 * context.resources.displayMetrics.density).toInt(),
                (4 * context.resources.displayMetrics.density).toInt()
            ).apply {
                gravity = Gravity.CENTER_HORIZONTAL
                bottomMargin = 16
            }
        }
        sheetContainer.addView(handleBar)
        
        val titleView = TextView(context).apply {
            text = listTitle
            textSize = 20f
            setTextColor(Color.BLACK)
            gravity = Gravity.CENTER
            setPadding(0, 8, 0, 24)
            typeface = android.graphics.Typeface.DEFAULT_BOLD
        }
        sheetContainer.addView(titleView)
        
        val scrollView = ScrollView(context).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                weight = 1f
            }
        }
        
        val promotionListContainer = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
        }
        
        promotions.forEachIndexed { _, (title, id) ->
            val cardContainer = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                ).apply {
                    setMargins(16, 32, 16, 8)
                }
            }
            
            val promotionCard = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(
                    (16 * context.resources.displayMetrics.density).toInt(),
                    (16 * context.resources.displayMetrics.density).toInt(),
                    (16 * context.resources.displayMetrics.density).toInt(),
                    (16 * context.resources.displayMetrics.density).toInt()
                )
                
                val drawable = android.graphics.drawable.GradientDrawable().apply {
                    setColor(Color.WHITE)
                    cornerRadius = 12f * context.resources.displayMetrics.density
                    setStroke(4, Color.parseColor("#E5E7EB"))
                }
                background = drawable
                
                isClickable = true
                isFocusable = true
                
                val rippleDrawable = android.graphics.drawable.RippleDrawable(
                    android.content.res.ColorStateList.valueOf(Color.parseColor("#10000000")),
                    drawable,
                    null
                )
                background = rippleDrawable
                
                setOnClickListener {
                    handlePromoCodeCopy(id)
                    dismissWithAnimation(rootView, container) {
                        onPromotionClick(id)
                    }
                }
            }
            
            var cashbackText = ""
            
            val promoData = getPromotionData(id)
            if (promoData != null) {
                val rewardText = promoData["rewardText"] as? String ?: promoData["description"] as? String ?: ""
                if (rewardText.isNotEmpty()) {
                    val cashbackRegex = "(\\d+% Cashback)".toRegex()
                    val cashbackMatch = cashbackRegex.find(rewardText)
                    cashbackText = cashbackMatch?.value ?: ""
                }
            }
            
            val cleanTitle = title
            
            val titleContainer = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                )
            }
            
            var displayTitle = cleanTitle
            var timeLabel: String? = null
            
            val startsAt = getStartsAtForPromotion(id)
            if (startsAt != null) {
                val startDiff = calculateDaysDifference(startsAt)
                timeLabel = when {
                    startDiff < 3 -> "NEW!"
                    startDiff <= 7 -> "THIS WEEK!"
                    else -> null
                }
            }
            
            if (timeLabel != null) {
                val timeLabels = listOf("THIS WEEK!", "NEW!", "TODAY!")
                for (label in timeLabels) {
                    displayTitle = displayTitle.replace(label, "").trim()
                }
            }
            
            timeLabel?.let { label ->
                val labelView = TextView(context).apply {
                    text = label
                    textSize = 12f
                    setTextColor(Color.parseColor("#047857"))
                    typeface = android.graphics.Typeface.DEFAULT_BOLD
                    setPadding(
                        (8 * context.resources.displayMetrics.density).toInt(),
                        (2 * context.resources.displayMetrics.density).toInt(),
                        (8 * context.resources.displayMetrics.density).toInt(),
                        (2 * context.resources.displayMetrics.density).toInt()
                    )
                    
                    val bgDrawable = android.graphics.drawable.GradientDrawable().apply {
                        setColor(Color.parseColor("#ECFDF5"))
                        cornerRadius = 4f * context.resources.displayMetrics.density
                    }
                    background = bgDrawable
                    
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    ).apply {
                        rightMargin = (8 * context.resources.displayMetrics.density).toInt()
                    }
                }
                titleContainer.addView(labelView)
            }
            
            val titleView = TextView(context).apply {
                text = displayTitle
                textSize = 16f
                setTextColor(Color.parseColor("#374151"))
                gravity = Gravity.START
                maxLines = 2
                layoutParams = LinearLayout.LayoutParams(
                    0,
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                    1f
                )
            }
            titleContainer.addView(titleView)
            promotionCard.addView(titleContainer)
            
            val spacer = View(context).apply {
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    (12 * context.resources.displayMetrics.density).toInt()
                )
            }
            promotionCard.addView(spacer)
            
            val bottomContainer = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                )
            }
            
            if (cashbackText.isNotEmpty()) {
                val cashbackView = TextView(context).apply {
                    text = cashbackText
                    textSize = 14f
                    setTextColor(Color.parseColor("#0B72AC"))
                    gravity = Gravity.START
                    typeface = android.graphics.Typeface.DEFAULT
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    ).apply {
                        rightMargin = (8 * context.resources.displayMetrics.density).toInt()
                    }
                }
                bottomContainer.addView(cashbackView)
            }
            
            val promoCode = getPromoCodeForPromotion(id)
            if (promoCode != null && promoCode.isNotEmpty()) {
                if (cashbackText.isNotEmpty()) {
                    val bulletView = TextView(context).apply {
                        text = "•"
                        textSize = 14f
                        setTextColor(Color.parseColor("#6B7280"))
                        layoutParams = LinearLayout.LayoutParams(
                            LinearLayout.LayoutParams.WRAP_CONTENT,
                            LinearLayout.LayoutParams.WRAP_CONTENT
                        ).apply {
                            rightMargin = (8 * context.resources.displayMetrics.density).toInt()
                        }
                    }
                    bottomContainer.addView(bulletView)
                }
                
                val promoCodeButton = LinearLayout(context).apply {
                    orientation = LinearLayout.HORIZONTAL
                    gravity = Gravity.CENTER_VERTICAL
                    setPadding(
                        (12 * context.resources.displayMetrics.density).toInt(),
                        (6 * context.resources.displayMetrics.density).toInt(),
                        (12 * context.resources.displayMetrics.density).toInt(),
                        (6 * context.resources.displayMetrics.density).toInt()
                    )
                    
                    val bgDrawable = android.graphics.drawable.GradientDrawable().apply {
                        setColor(Color.parseColor("#EFF6FF"))
                        cornerRadius = 8f * context.resources.displayMetrics.density
                    }
                    
                    val rippleDrawable = android.graphics.drawable.RippleDrawable(
                        android.content.res.ColorStateList.valueOf(Color.parseColor("#10000000")),
                        bgDrawable,
                        null
                    )
                    background = rippleDrawable
                    
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    ).apply {
                        rightMargin = (8 * context.resources.displayMetrics.density).toInt()
                    }
                    
                    isClickable = true
                    isFocusable = true
                    
                    setOnTouchListener { view, event ->
                        when (event.action) {
                            android.view.MotionEvent.ACTION_DOWN -> {
                                view.animate()
                                    .scaleX(0.95f)
                                    .scaleY(0.95f)
                                    .alpha(0.8f)
                                    .setDuration(100)
                                    .start()
                                true
                            }
                            android.view.MotionEvent.ACTION_UP -> {
                                view.animate()
                                    .scaleX(1.0f)
                                    .scaleY(1.0f)
                                    .alpha(1.0f)
                                    .setDuration(100)
                                    .start()
                                
                                handlePromoCodeCopy(id)
                                dismissWithAnimation(rootView, container) {
                                    onPromotionClick(id)
                                }
                                true
                            }
                            android.view.MotionEvent.ACTION_CANCEL -> {
                                view.animate()
                                    .scaleX(1.0f)
                                    .scaleY(1.0f)
                                    .alpha(1.0f)
                                    .setDuration(100)
                                    .start()
                                true
                            }
                            else -> false
                        }
                    }
                }
                
                val tagIcon = createHeaderTagIcon()
                promoCodeButton.addView(tagIcon)
                
                val promoCodeView = TextView(context).apply {
                    text = promoCode
                    textSize = 10f
                    setTextColor(Color.parseColor("#0B72AC"))
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    ).apply {
                        leftMargin = (4 * context.resources.displayMetrics.density).toInt()
                    }
                }
                promoCodeButton.addView(promoCodeView)
                bottomContainer.addView(promoCodeButton)
            }
            
            val timeRemaining = getTimeRemainingForPromotion(id)
            if (timeRemaining != null) {
                if (cashbackText.isNotEmpty() || (promoCode != null && promoCode.isNotEmpty())) {
                    val bulletView2 = TextView(context).apply {
                        text = "•"
                        textSize = 14f
                        setTextColor(Color.parseColor("#6B7280"))
                        layoutParams = LinearLayout.LayoutParams(
                            LinearLayout.LayoutParams.WRAP_CONTENT,
                            LinearLayout.LayoutParams.WRAP_CONTENT
                        ).apply {
                            rightMargin = (8 * context.resources.displayMetrics.density).toInt()
                        }
                    }
                    bottomContainer.addView(bulletView2)
                }
                
                val timeView = TextView(context).apply {
                    text = timeRemaining
                    textSize = 12f
                    setTextColor(Color.parseColor("#6B7280"))
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    )
                }
                bottomContainer.addView(timeView)
            }
            
            promotionCard.addView(bottomContainer)
            cardContainer.addView(promotionCard)
            promotionListContainer.addView(cardContainer)
        }
        
        scrollView.addView(promotionListContainer)
        sheetContainer.addView(scrollView)
        
        rootView.setOnClickListener {
            dismissWithAnimation(rootView, container) {
                onClose()
            }
        }
        
        rootView.addView(sheetContainer)
        return rootView
    }
    
    private fun dismissWithAnimation(rootView: View, container: ViewGroup, onComplete: () -> Unit) {
        val sheetChild = (rootView as RelativeLayout).getChildAt(0)
        
        sheetChild?.animate()
            ?.translationY(container.height.toFloat())
            ?.setDuration(250)
            ?.setInterpolator(android.view.animation.AccelerateInterpolator())
            ?.withEndAction {
                container.removeView(rootView)
                onComplete()
            }
            ?.start()
    }
    
    private fun createHeaderTagIcon(): View {
        return android.widget.ImageView(context).apply {
            setImageDrawable(createTagIconDrawable())
            scaleType = android.widget.ImageView.ScaleType.CENTER_INSIDE
            layoutParams = LinearLayout.LayoutParams(
                (12 * context.resources.displayMetrics.density).toInt(),
                (12 * context.resources.displayMetrics.density).toInt()
            )
        }
    }
    
    private fun createTagIconDrawable(): android.graphics.drawable.Drawable {
        return object : android.graphics.drawable.Drawable() {
            private val paint = android.graphics.Paint().apply {
                color = Color.parseColor("#0B72AC")
                style = android.graphics.Paint.Style.STROKE
                strokeWidth = (1 * context.resources.displayMetrics.density) // Thinner stroke
                strokeCap = android.graphics.Paint.Cap.ROUND
                strokeJoin = android.graphics.Paint.Join.ROUND
                isAntiAlias = true
            }
            
            override fun draw(canvas: android.graphics.Canvas) {
                val bounds = getBounds()
                val scale = minOf(bounds.width(), bounds.height()) / 24f
                
                canvas.save()
                canvas.translate(bounds.left.toFloat(), bounds.top.toFloat())
                canvas.scale(scale, scale)
                
                val path = android.graphics.Path().apply {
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
                
                val holePaint = android.graphics.Paint().apply {
                    color = Color.parseColor("#0B72AC")
                    style = android.graphics.Paint.Style.FILL
                    isAntiAlias = true
                }
                canvas.drawCircle(7f, 7f, 1f, holePaint)
                
                canvas.restore()
            }
            
            override fun setAlpha(alpha: Int) {
                paint.alpha = alpha
            }
            
            override fun setColorFilter(colorFilter: android.graphics.ColorFilter?) {
                paint.colorFilter = colorFilter
            }
            
            override fun getOpacity(): Int {
                return android.graphics.PixelFormat.TRANSLUCENT
            }
        }
    }
    
    private fun getPromotionData(promotionId: String): Map<String, Any>? {
        promotionData ?: return null
        
        // Check featured promotion
        val featuredPromotion = promotionData["featuredPromotion"] as? Map<String, Any>
        if (featuredPromotion != null && featuredPromotion["id"] == promotionId) {
            return featuredPromotion
        }
        
        // Check regular promotions
        val promotions = promotionData["promotions"] as? List<Map<String, Any>>
        promotions?.forEach { promotion ->
            if (promotion["id"] == promotionId) {
                return promotion
            }
        }
        
        return null
    }
    
    private fun getPromoCodeForPromotion(promotionId: String): String? {
        val promotion = getPromotionData(promotionId) ?: return null
        return promotion["couponCode"] as? String ?: promotion["code"] as? String
    }
    
    private fun getTimeRemainingForPromotion(promotionId: String): String? {
        promotionData ?: return null
        
        // Check featured promotion
        val featuredPromotion = promotionData["featuredPromotion"] as? Map<String, Any>
        if (featuredPromotion != null && featuredPromotion["id"] == promotionId) {
            return calculateTimeRemaining(featuredPromotion["endsAt"] as? String)
        }
        
        // Check regular promotions
        val promotions = promotionData["promotions"] as? List<Map<String, Any>>
        promotions?.forEach { promotion ->
            if (promotion["id"] == promotionId) {
                return calculateTimeRemaining(promotion["endsAt"] as? String)
            }
        }
        
        return null
    }
    
    private fun calculateTimeRemaining(endsAt: String?): String? {
        if (endsAt == null) return null
        
        return try {
            val formatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US)
            formatter.timeZone = TimeZone.getTimeZone("UTC")
            val expirationDate = formatter.parse(endsAt) ?: return null
            
            val now = Calendar.getInstance().time
            val timeDiff = expirationDate.time - now.time
            
            if (timeDiff <= 0) return null
            
            val days = TimeUnit.MILLISECONDS.toDays(timeDiff)
            
            if (days > 7) return null
            
            val hours = TimeUnit.MILLISECONDS.toHours(timeDiff) % 24
            
            when {
                days > 1 -> "ends in ${days}d"
                days == 1L -> "ends tomorrow"
                hours > 1 -> "ends in ${hours}h"
                hours == 1L -> "ends in 1h"
                else -> "ends today"
            }
        } catch (e: Exception) {
            null
        }
    }
    
    private fun getStartsAtForPromotion(promotionId: String): String? {
        promotionData ?: return null
        
        // Check featured promotion
        val featuredPromotion = promotionData["featuredPromotion"] as? Map<String, Any>
        if (featuredPromotion != null && featuredPromotion["id"] == promotionId) {
            return featuredPromotion["startsAt"] as? String
        }
        
        // Check regular promotions
        val promotions = promotionData["promotions"] as? List<Map<String, Any>>
        promotions?.forEach { promotion ->
            if (promotion["id"] == promotionId) {
                return promotion["startsAt"] as? String
            }
        }
        
        return null
    }
    
    private fun calculateDaysDifference(dateStr: String): Int {
        return try {
            val formatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US)
            formatter.timeZone = TimeZone.getTimeZone("UTC")
            val startDate = formatter.parse(dateStr) ?: return Int.MAX_VALUE
            
            val now = Calendar.getInstance()
            val startCalendar = Calendar.getInstance().apply {
                time = startDate
            }
            
            val nowDayOfYear = now.get(Calendar.DAY_OF_YEAR)
            val nowYear = now.get(Calendar.YEAR)
            val startDayOfYear = startCalendar.get(Calendar.DAY_OF_YEAR)
            val startYear = startCalendar.get(Calendar.YEAR)
            
            val daysDiff = if (nowYear == startYear) {
                Math.abs(nowDayOfYear - startDayOfYear)
            } else {
                val diffInMillis = Math.abs(now.timeInMillis - startCalendar.timeInMillis)
                (diffInMillis / (24 * 60 * 60 * 1000)).toInt()
            }
            
            return daysDiff
        } catch (e: Exception) {
            return Int.MAX_VALUE
        }
    }
    
    private fun handlePromoCodeCopy(promotionId: String) {
        val promoCode = getPromoCodeForPromotion(promotionId)
        if (promoCode != null && promoCode.isNotEmpty() && promoCode.trim().isNotEmpty()) {
            val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as android.content.ClipboardManager
            val clip = android.content.ClipData.newPlainText("Promo Code", promoCode)
            clipboard.setPrimaryClip(clip)
            
            showCopiedToast(promoCode)
        }
    }
    
    private fun showCopiedToast(promoCode: String) {
        val layout = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(
                (20 * context.resources.displayMetrics.density).toInt(),
                (12 * context.resources.displayMetrics.density).toInt(),
                (20 * context.resources.displayMetrics.density).toInt(),
                (12 * context.resources.displayMetrics.density).toInt()
            )

            val backgroundDrawable = android.graphics.drawable.GradientDrawable().apply {
                setColor(Color.parseColor("#CC000000"))
                cornerRadius = 12f * context.resources.displayMetrics.density
            }
            background = backgroundDrawable
        }

        val textView = TextView(context).apply {
            text = "✓ $promoCode copied"
            setTextColor(Color.WHITE)
            textSize = 16f
        }

        layout.addView(textView)

        val toast = android.widget.Toast(context).apply {
            duration = android.widget.Toast.LENGTH_LONG
            val xOffset = (20 * context.resources.displayMetrics.density).toInt()
            val yOffset = (40 * context.resources.displayMetrics.density).toInt()
            setGravity(android.view.Gravity.BOTTOM or android.view.Gravity.END, xOffset, yOffset)
            view = layout
        }
        toast.show()
    }
}