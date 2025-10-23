package com.flipgive.rnbuttonsdk

import android.content.Context
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.RelativeLayout
import android.widget.TextView
import com.usebutton.sdk.purchasepath.*

object ConfirmationDialog {
    
    private const val TAG = "ConfirmationDialog"
    
    fun show(
        context: Context,
        browser: BrowserInterface,
        title: String,
        message: String,
        stayButtonTitle: String,
        leaveButtonTitle: String,
        completion: (Boolean) -> Unit
    ) {
        Log.d(TAG, "🔍 DEBUG: show called")
        
        Handler(Looper.getMainLooper()).post {
            try {
                val container = browser.viewContainer
                if (container != null) {
                    val dialogView = createDialogView(
                        context,
                        title,
                        message,
                        stayButtonTitle,
                        leaveButtonTitle,
                        completion
                    )
                    
                    container.addView(dialogView)
                    
                    Log.d(TAG, "🟢 Confirmation dialog shown in browser container")
                } else {
                    Log.e(TAG, "Browser view container is null")
                    completion(false) // Default to staying
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error creating dialog overlay", e)
                completion(false) // Default to staying
            }
        }
    }
    
    fun showExitConfirmationAlert(
        title: String? = null,
        message: String? = null,
        stayButtonTitle: String? = null,
        leaveButtonTitle: String? = null
    ): ConfirmationDialog {
        // This method provides default values if not specified
        // and returns a ConfirmationDialog instance for method chaining
        Log.d(TAG, "🔍 DEBUG: showExitConfirmationAlert called with defaults")
        return this
    }
    
    private fun createDialogView(
        context: Context,
        title: String,
        message: String,
        stayButtonTitle: String,
        leaveButtonTitle: String,
        completion: (Boolean) -> Unit
    ): FrameLayout {
        Log.d(TAG, "🔍 DEBUG: Creating dialog view")
        
        val density = context.resources.displayMetrics.density
        
        // Main overlay container
        val overlay = FrameLayout(context).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            setBackgroundColor(Color.parseColor("#80000000")) // Semi-transparent black
            
            // Handle background tap to dismiss (stay)
            setOnClickListener {
                Log.d(TAG, "🔍 Background tapped - defaults to stay")
                (parent as? ViewGroup)?.removeView(this)
                completion(false)
            }
        }
        
        // Dialog container
        val dialogContainer = RelativeLayout(context).apply {
            layoutParams = FrameLayout.LayoutParams(
                (350 * density).toInt(),
                RelativeLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                gravity = Gravity.CENTER
            }
            
            // Dialog background
            background = GradientDrawable().apply {
                setColor(Color.WHITE)
                cornerRadius = 12 * density
                setStroke(0, Color.TRANSPARENT)
            }
            
            // Shadow effect
            elevation = 8 * density
            
            // Prevent clicks from passing through
            setOnClickListener { /* Do nothing - absorb click */ }
        }
        
        // Title
        val titleView = TextView(context).apply {
            id = 1001
            text = title
            textSize = 20f
            setTypeface(null, android.graphics.Typeface.BOLD)
            gravity = Gravity.CENTER
            setTextColor(Color.parseColor("#333333"))
            
            layoutParams = RelativeLayout.LayoutParams(
                RelativeLayout.LayoutParams.MATCH_PARENT,
                RelativeLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = (24 * density).toInt()
                leftMargin = (40 * density).toInt()
                rightMargin = (40 * density).toInt()
            }
        }
        
        // Message
        val messageView = TextView(context).apply {
            id = 1002
            text = message
            textSize = 14f
            gravity = Gravity.CENTER
            setTextColor(Color.parseColor("#666666"))
            
            layoutParams = RelativeLayout.LayoutParams(
                RelativeLayout.LayoutParams.MATCH_PARENT,
                RelativeLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                addRule(RelativeLayout.BELOW, titleView.id)
                topMargin = (12 * density).toInt()
                leftMargin = (40 * density).toInt()
                rightMargin = (40 * density).toInt()
            }
        }
        
        // Separator line
        val separator = android.view.View(context).apply {
            id = 1003
            setBackgroundColor(Color.parseColor("#E0E0E0"))
            
            layoutParams = RelativeLayout.LayoutParams(
                RelativeLayout.LayoutParams.MATCH_PARENT,
                (0.5 * density).toInt()
            ).apply {
                addRule(RelativeLayout.BELOW, messageView.id)
                topMargin = (24 * density).toInt()
            }
        }
        
        // Button container
        val buttonContainer = LinearLayout(context).apply {
            id = 1004
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            
            layoutParams = RelativeLayout.LayoutParams(
                RelativeLayout.LayoutParams.MATCH_PARENT,
                RelativeLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                addRule(RelativeLayout.BELOW, separator.id)
                topMargin = (16 * density).toInt()
                leftMargin = (30 * density).toInt()
                rightMargin = (30 * density).toInt()
                bottomMargin = (20 * density).toInt()
            }
        }
        
        // Stay button
        val stayButton = createStyledButton(
            context,
            stayButtonTitle,
            Color.parseColor("#666666"), // Text color
            Color.WHITE, // Background color
            Color.parseColor("#CCCCCC"), // Border color
            density
        ) {
            Log.d(TAG, "🔍 Stay button tapped")
            (overlay.parent as? ViewGroup)?.removeView(overlay)
            completion(false)
        }
        
        // Leave button
        val leaveButton = createStyledButton(
            context,
            leaveButtonTitle,
            Color.WHITE, // Text color
            Color.parseColor("#074A7B"), // Background color (Button SDK blue)
            Color.parseColor("#074A7B"), // Border color
            density
        ) {
            Log.d(TAG, "🔍 Leave button tapped")
            (overlay.parent as? ViewGroup)?.removeView(overlay)
            completion(true)
        }
        
        // Add buttons to container with equal weight
        val buttonParams = LinearLayout.LayoutParams(
            0,
            (44 * density).toInt(),
            1f
        )
        
        stayButton.layoutParams = buttonParams.apply { rightMargin = (5 * density).toInt() }
        leaveButton.layoutParams = buttonParams.apply { leftMargin = (5 * density).toInt() }
        
        buttonContainer.addView(stayButton)
        buttonContainer.addView(leaveButton)
        
        // Assemble dialog
        dialogContainer.addView(titleView)
        dialogContainer.addView(messageView)
        dialogContainer.addView(separator)
        dialogContainer.addView(buttonContainer)
        
        overlay.addView(dialogContainer)
        
        // Animate in
        dialogContainer.scaleX = 0.8f
        dialogContainer.scaleY = 0.8f
        dialogContainer.alpha = 0f
        
        dialogContainer.animate()
            .scaleX(1f)
            .scaleY(1f)
            .alpha(1f)
            .setDuration(300)
            .setInterpolator(android.view.animation.DecelerateInterpolator())
            .start()
        
        return overlay
    }
    
    private fun createStyledButton(
        context: Context,
        text: String,
        textColor: Int,
        backgroundColor: Int,
        borderColor: Int,
        density: Float,
        onClick: () -> Unit
    ): Button {
        return Button(context).apply {
            this.text = text
            setTextColor(textColor)
            textSize = 16f
            setTypeface(null, android.graphics.Typeface.NORMAL)
            
            // Button background
            background = GradientDrawable().apply {
                setColor(backgroundColor)
                cornerRadius = 8 * density
                setStroke((1 * density).toInt(), borderColor)
            }
            
            // Click effect
            setOnTouchListener { view, event ->
                when (event.action) {
                    android.view.MotionEvent.ACTION_DOWN -> {
                        view.animate().scaleX(0.95f).scaleY(0.95f).alpha(0.8f).setDuration(100).start()
                    }
                    android.view.MotionEvent.ACTION_UP,
                    android.view.MotionEvent.ACTION_CANCEL -> {
                        view.animate().scaleX(1f).scaleY(1f).alpha(1f).setDuration(100).start()
                    }
                }
                false
            }
            
            setOnClickListener {
                onClick()
            }
        }
    }
}