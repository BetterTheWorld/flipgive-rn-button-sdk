package com.flipgive.rnbuttonsdk

import android.app.Activity
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.util.Log
import android.view.Gravity
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView

object GlobalLoaderManager {
    
    private const val TAG = "GlobalLoaderManager"
    private var currentLoader: FrameLayout? = null
    
    fun showLoader(
        activity: Activity,
        message: String = "Loading...",
        color: Int = Color.parseColor("#074A7B")
    ) {
        Log.d(TAG, "Showing loader with message: $message")
        
        activity.runOnUiThread {
            try {
                hideLoader() // Remove any existing loader
                
                val loader = createLoaderView(activity, message, color, false)
                val contentView = activity.findViewById<ViewGroup>(android.R.id.content)
                contentView.addView(loader)
                
                currentLoader = loader
                
                Log.d(TAG, "Loader shown successfully")
            } catch (e: Exception) {
                Log.e(TAG, "Error showing loader", e)
            }
        }
    }
    
    fun showCopyLoader(
        activity: Activity,
        message: String,
        color: Int = Color.parseColor("#0B72AC")
    ) {
        Log.d(TAG, "Showing copy loader with message: $message")
        
        activity.runOnUiThread {
            try {
                hideLoader() // Remove any existing loader
                
                val loader = createCopyLoaderView(activity, message, color)
                val contentView = activity.findViewById<ViewGroup>(android.R.id.content)
                contentView.addView(loader)
                
                currentLoader = loader
                
                Log.d(TAG, "Copy loader shown successfully")
            } catch (e: Exception) {
                Log.e(TAG, "Error showing copy loader", e)
            }
        }
    }
    
    fun hideLoader() {
        currentLoader?.let { loader ->
            try {
                Log.d(TAG, "Hiding loader")
                
                // Animate out
                loader.animate()
                    .alpha(0f)
                    .setDuration(200)
                    .withEndAction {
                        try {
                            (loader.parent as? ViewGroup)?.removeView(loader)
                        } catch (e: Exception) {
                            Log.w(TAG, "Error removing loader from parent", e)
                        }
                    }
                    .start()
                
                currentLoader = null
            } catch (e: Exception) {
                Log.e(TAG, "Error hiding loader", e)
            }
        }
    }
    
    private fun createLoaderView(
        activity: Activity,
        message: String,
        color: Int,
        isCopyLoader: Boolean
    ): FrameLayout {
        val density = activity.resources.displayMetrics.density
        
        // Main overlay container
        val overlay = FrameLayout(activity).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            setBackgroundColor(Color.parseColor("#80000000")) // Semi-transparent black
        }
        
        // Loader container
        val loaderContainer = LinearLayout(activity).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            setPadding(
                (24 * density).toInt(),
                (16 * density).toInt(),
                (24 * density).toInt(),
                (16 * density).toInt()
            )
            
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                gravity = Gravity.CENTER
            }
            
            // Loader background
            background = GradientDrawable().apply {
                setColor(Color.WHITE)
                cornerRadius = 12 * density
            }
            
            // Shadow effect
            elevation = 8 * density
        }
        
        // Progress bar (only show for regular loader, not copy loader)
        if (!isCopyLoader) {
            val progressBar = ProgressBar(activity).apply {
                layoutParams = LinearLayout.LayoutParams(
                    (24 * density).toInt(),
                    (24 * density).toInt()
                ).apply {
                    rightMargin = (16 * density).toInt()
                }
                
                // Tint the progress bar
                indeterminateDrawable?.setTint(color)
            }
            loaderContainer.addView(progressBar)
        }
        
        // Message text
        val messageText = TextView(activity).apply {
            text = message
            textSize = 16f
            setTextColor(Color.parseColor("#333333"))
            gravity = Gravity.CENTER_VERTICAL
            
            if (isCopyLoader) {
                setTypeface(null, android.graphics.Typeface.BOLD)
                setTextColor(color)
            }
        }
        
        loaderContainer.addView(messageText)
        overlay.addView(loaderContainer)
        
        // Animate in
        loaderContainer.scaleX = 0.8f
        loaderContainer.scaleY = 0.8f
        loaderContainer.alpha = 0f
        overlay.alpha = 0f
        
        overlay.animate()
            .alpha(1f)
            .setDuration(200)
            .start()
        
        loaderContainer.animate()
            .scaleX(1f)
            .scaleY(1f)
            .alpha(1f)
            .setDuration(300)
            .setInterpolator(android.view.animation.DecelerateInterpolator())
            .start()
        
        return overlay
    }
    
    private fun createCopyLoaderView(
        activity: Activity,
        message: String,
        color: Int
    ): FrameLayout {
        val density = activity.resources.displayMetrics.density
        
        // Main overlay container
        val overlay = FrameLayout(activity).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            setBackgroundColor(Color.parseColor("#80000000")) // Semi-transparent black
        }
        
        // Copy loader container - styled like Expo module
        val loaderContainer = LinearLayout(activity).apply {
            orientation = LinearLayout.VERTICAL
            gravity = android.view.Gravity.CENTER
            setPadding(
                (32 * density).toInt(),
                (24 * density).toInt(),
                (32 * density).toInt(),
                (24 * density).toInt()
            )
            
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                gravity = android.view.Gravity.CENTER
            }
            
            // Loader background
            background = android.graphics.drawable.GradientDrawable().apply {
                setColor(Color.WHITE)
                cornerRadius = 16 * density
            }
            
            // Shadow effect
            elevation = 8 * density
        }
        
        // Activity indicator (scaled like iOS)
        val progressBar = ProgressBar(activity).apply {
            layoutParams = LinearLayout.LayoutParams(
                (24 * density * 1.2f).toInt(), // Scaled 1.2x like iOS
                (24 * density * 1.2f).toInt()
            ).apply {
                bottomMargin = (16 * density).toInt()
            }
            
            // Tint the progress bar
            indeterminateDrawable?.setTint(color)
        }
        
        // Top message (e.g., "Copying to clipboard...")
        val topMessage = TextView(activity).apply {
            text = message
            textSize = 16f
            setTextColor(Color.parseColor("#6B7280")) // Match iOS gray color
            gravity = android.view.Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = (16 * density).toInt()
            }
        }
        
        // Promo code "pill" container
        val promoPill = LinearLayout(activity).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = android.view.Gravity.CENTER_VERTICAL
            setPadding(
                (12 * density).toInt(),
                (6 * density).toInt(), // Match iOS padding
                (12 * density).toInt(),
                (6 * density).toInt()
            )
            
            background = android.graphics.drawable.GradientDrawable().apply {
                setColor(Color.parseColor("#EFF6FF")) // Match iOS blue background
                cornerRadius = 8 * density
            }
            
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = (16 * density).toInt()
            }
        }
        
        // Tag icon in the pill (simplified for now - ideally would be SVG)
        val tagIcon = android.view.View(activity).apply {
            layoutParams = LinearLayout.LayoutParams(
                (12 * density).toInt(),
                (12 * density).toInt()
            ).apply {
                rightMargin = (6 * density).toInt()
            }
            background = android.graphics.drawable.GradientDrawable().apply {
                setColor(color)
                cornerRadius = 2 * density
            }
        }
        
        // Extract promo code from message if possible
        val promoCode = extractPromoCodeFromMessage(message)
        val codeText = TextView(activity).apply {
            text = promoCode
            textSize = 10f // Match iOS font size
            setTextColor(color)
        }
        
        promoPill.addView(tagIcon)
        promoPill.addView(codeText)
        
        // Bottom loading text
        val loadingText = TextView(activity).apply {
            text = "Loading promotion..."
            textSize = 14f
            setTextColor(Color.parseColor("#9CA3AF")) // Match iOS gray color
            gravity = android.view.Gravity.CENTER
        }
        
        loaderContainer.addView(progressBar)
        loaderContainer.addView(topMessage)
        loaderContainer.addView(promoPill)
        loaderContainer.addView(loadingText)
        overlay.addView(loaderContainer)
        
        // Animate in
        loaderContainer.scaleX = 0.8f
        loaderContainer.scaleY = 0.8f
        loaderContainer.alpha = 0f
        overlay.alpha = 0f
        
        overlay.animate()
            .alpha(1f)
            .setDuration(200)
            .start()
        
        loaderContainer.animate()
            .scaleX(1f)
            .scaleY(1f)
            .alpha(1f)
            .setDuration(300)
            .setInterpolator(android.view.animation.DecelerateInterpolator())
            .start()
        
        return overlay
    }
    
    private fun extractPromoCodeFromMessage(message: String): String {
        // Try to extract promo code from messages like "Copying SAVE10 to clipboard..."
        val words = message.split(" ")
        for (word in words) {
            if (word.length >= 3 && word.all { it.isLetterOrDigit() } && word.any { it.isLetter() }) {
                return word
            }
        }
        return "PROMO"
    }
}