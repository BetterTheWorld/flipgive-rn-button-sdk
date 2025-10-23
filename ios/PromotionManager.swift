import Foundation
import UIKit
import Button
import WebKit

class PromotionManager: NSObject {
    
    private var promotionData: NSDictionary
    private var onPromotionClickCallback: ((String, BrowserInterface?) -> Void)?
    private var badgeLabel: String?
    private var listTitle: String?
    private var badgeFontSize: CGFloat
    
    private var isButtonVisible = true
    private var isButtonForceHidden = false
    private var promotionBadge: UIView?
    private weak var browser: BrowserInterface?
    private var promotions: [[String: Any]] = []
    private var featuredPromotion: [String: Any]?
    private var merchantName: String?
    private var rewardText: String?
    private weak var webView: WKWebView?
    private var badgeView: UIView?
    private var displayLink: CADisplayLink?
    
    init(promotionData: NSDictionary,
         onPromotionClickCallback: @escaping (String, BrowserInterface?) -> Void,
         badgeLabel: String? = nil,
         listTitle: String? = nil,
         badgeFontSize: CGFloat = 11.0) {
        
        self.promotionData = promotionData
        self.onPromotionClickCallback = onPromotionClickCallback
        self.badgeLabel = badgeLabel
        self.listTitle = listTitle
        self.badgeFontSize = badgeFontSize
        
        if let promotionsArray = promotionData["promotions"] as? [[String: Any]] {
            self.promotions = promotionsArray
            print("🟢 PromotionManager initialized with \(promotions.count) promotions")
        } else {
            print("⚠️ PromotionManager: No promotions data found")
        }
        
        self.featuredPromotion = promotionData["featuredPromotion"] as? [String: Any]
        self.merchantName = promotionData["merchantName"] as? String
        self.rewardText = promotionData["rewardText"] as? String
        
        if let featured = featuredPromotion {
            print("🟢 Featured promotion: \(featured["description"] ?? "No description")")
        }
    }
    
    deinit {
        if let webView = self.webView {
            webView.scrollView.removeObserver(self, forKeyPath: "contentOffset")
        }
        displayLink?.invalidate()
        displayLink = nil
    }
    
    func setOnPromotionClickCallback(_ callback: @escaping (String, BrowserInterface?) -> Void) {
        self.onPromotionClickCallback = callback
    }
    
    func setupPromotionsBadge(for browser: BrowserInterface) {
        print("🟢 Setting up promotions badge for browser")
        
        self.browser = browser
        
        guard !promotions.isEmpty else {
            print("⚠️ No promotions to display badge for")
            return
        }
        
        let badgeView = createPromotionBadge(count: promotions.count)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(promotionsBadgeTapped))
        badgeView.addGestureRecognizer(tapGesture)
        badgeView.isUserInteractionEnabled = true
        
        browser.header.customActionView = badgeView
        self.promotionBadge = badgeView
        self.badgeView = badgeView
        
        setupWebViewScrollMonitoring(browser: browser)
        
        print("🟢 Promotion badge set as customActionView in header")
    }
    
    @objc private func promotionsBadgeTapped() {
        print("🟢 Promotions badge tapped in header")
        showPromotionsList()
    }
    
    private func createPromotionBadge(count: Int) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = UIColor(red: 0.976, green: 0.976, blue: 0.984, alpha: 1.0)
        containerView.layer.cornerRadius = 13
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        let scaleFactor = self.badgeFontSize / 11.0
        let scaledIconSize = 12.0 * scaleFactor
        
        let iconView = createTagIcon(fontScale: scaleFactor)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = self.badgeLabel ?? "Offers"
        titleLabel.font = UIFont.systemFont(ofSize: self.badgeFontSize)
        titleLabel.textColor = UIColor(red: 0.043, green: 0.447, blue: 0.675, alpha: 1.0)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(iconView)
        containerView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 6),
            iconView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: scaledIconSize),
            iconView.heightAnchor.constraint(equalToConstant: scaledIconSize),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 3),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -6),
            titleLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            containerView.heightAnchor.constraint(equalToConstant: 26),
            containerView.widthAnchor.constraint(greaterThanOrEqualToConstant: 50)
        ])
        
        return containerView
    }
    
    private func createTagIcon(fontScale: CGFloat) -> UIView {
        let iconView = UIView()
        iconView.backgroundColor = .clear
        
        let shapeLayer = CAShapeLayer()
        let scale = (12.0 / 24.0) * fontScale
        
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 7 * scale, y: 3 * scale))
        path.addLine(to: CGPoint(x: 12 * scale, y: 3 * scale))
        path.addCurve(to: CGPoint(x: 13.414 * scale, y: 3.586 * scale),
                     controlPoint1: CGPoint(x: 12.512 * scale, y: 3 * scale),
                     controlPoint2: CGPoint(x: 13.024 * scale, y: 3.195 * scale))
        path.addLine(to: CGPoint(x: 20.414 * scale, y: 10.586 * scale))
        path.addCurve(to: CGPoint(x: 20.414 * scale, y: 13.414 * scale),
                     controlPoint1: CGPoint(x: 21.195 * scale, y: 11.367 * scale),
                     controlPoint2: CGPoint(x: 21.195 * scale, y: 12.633 * scale))
        path.addLine(to: CGPoint(x: 13.414 * scale, y: 20.414 * scale))
        path.addCurve(to: CGPoint(x: 10.586 * scale, y: 20.414 * scale),
                     controlPoint1: CGPoint(x: 12.633 * scale, y: 21.195 * scale),
                     controlPoint2: CGPoint(x: 11.367 * scale, y: 21.195 * scale))
        path.addLine(to: CGPoint(x: 3.586 * scale, y: 13.414 * scale))
        path.addCurve(to: CGPoint(x: 3 * scale, y: 12 * scale),
                     controlPoint1: CGPoint(x: 3.195 * scale, y: 12.976 * scale),
                     controlPoint2: CGPoint(x: 3 * scale, y: 12.512 * scale))
        path.addLine(to: CGPoint(x: 3 * scale, y: 7 * scale))
        path.addCurve(to: CGPoint(x: 7 * scale, y: 3 * scale),
                     controlPoint1: CGPoint(x: 3 * scale, y: 4.791 * scale),
                     controlPoint2: CGPoint(x: 4.791 * scale, y: 3 * scale))
        path.close()
        
        let dotPath = UIBezierPath(ovalIn: CGRect(x: 9 * scale, y: 9 * scale, width: 2 * scale, height: 2 * scale))
        path.append(dotPath)
        
        shapeLayer.path = path.cgPath
        shapeLayer.strokeColor = UIColor(red: 0.043, green: 0.447, blue: 0.675, alpha: 1.0).cgColor
        shapeLayer.lineWidth = 1.0 * fontScale
        shapeLayer.lineCap = .round
        shapeLayer.lineJoin = .round
        shapeLayer.fillColor = UIColor.clear.cgColor
        
        iconView.layer.addSublayer(shapeLayer)
        return iconView
    }
    
    private func showPromotionsList() {
        guard let browser = browser else {
            print("❌ Cannot show promotions - browser not available")
            return
        }
        
        let promotionsVC = PromotionBottomSheetViewController(
            promotions: promotions,
            listTitle: listTitle ?? "Available Promotions"
        ) { [weak self] promotionId in
            print("🟢 Promotion selected: \(promotionId)")
            
            // Find the promotion to get the coupon code
            let promotion = self?.promotions.first { ($0["id"] as? String) == promotionId }
            let couponCode = promotion?["couponCode"] as? String
            
            // Show appropriate loader based on whether there's a coupon code
            if let code = couponCode, !code.isEmpty {
                showCopyLoader(message: "Copying \(code) to clipboard...")
            } else {
                showGlobalLoader(message: "Loading promotion...")
            }
            
            self?.onPromotionClickCallback?(promotionId, browser)
            browser.dismiss()
        }
        
        if let viewController = getTopMostViewController() {
            if #available(iOS 13.0, *) {
                promotionsVC.modalPresentationStyle = .pageSheet
            } else {
                promotionsVC.modalPresentationStyle = .overCurrentContext
            }
            
            if #available(iOS 15.0, *) {
                if let sheet = promotionsVC.sheetPresentationController {
                    sheet.detents = [UISheetPresentationController.Detent.medium(), UISheetPresentationController.Detent.large()]
                    sheet.prefersGrabberVisible = true
                }
            }
            viewController.present(promotionsVC, animated: true)
        } else {
            print("❌ Cannot present promotions - no suitable view controller found")
        }
    }
    
    private func getTopMostViewController() -> UIViewController? {
        var keyWindow: UIWindow?
        
        if #available(iOS 13.0, *) {
            keyWindow = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first { $0.isKeyWindow }
        } else {
            keyWindow = UIApplication.shared.keyWindow
        }
        
        guard let window = keyWindow else {
            return getCurrentViewController()
        }
        
        var topViewController = window.rootViewController
        
        while let presentedViewController = topViewController?.presentedViewController {
            topViewController = presentedViewController
        }
        
        if let navigationController = topViewController as? UINavigationController {
            topViewController = navigationController.visibleViewController
        }
        
        if let tabBarController = topViewController as? UITabBarController {
            topViewController = tabBarController.selectedViewController
        }
        
        return topViewController
    }
    
    private func getCurrentViewController() -> UIViewController? {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            return window.rootViewController
        }
        return nil
    }
    
    func showPendingPromoCodeToast() {
        print("💡 Promo code toast functionality ready")
    }
    
    func showCopiedToastIfNeeded() {
        print("💡 Copy toast functionality ready")
    }
    
    
    func hideButton() {
        isButtonVisible = false
        print("💡 POC Promotion button hidden")
    }
    
    func showButton() {
        guard !isButtonForceHidden else {
            print("💡 POC Promotion button is force hidden, cannot show")
            return
        }
        isButtonVisible = true
        print("💡 POC Promotion button shown")
    }
    
    func updateButtonPosition() {
        print("💡 POC Updating promotion button position")
        print("  Current visibility: \(isButtonVisible)")
        print("  Force hidden: \(isButtonForceHidden)")
    }
    
    func debugCheckPosition() {
        print("💡 POC Debug check position:")
        print("  Button visible: \(isButtonVisible)")
        print("  Force hidden: \(isButtonForceHidden)")
        print("  Badge label: \(badgeLabel ?? "nil")")
        print("  List title: \(listTitle ?? "nil")")
        print("  Font size: \(badgeFontSize)")
    }
    
    func forceHideButton() {
        isButtonForceHidden = true
        isButtonVisible = false
        print("💡 POC Promotion button force hidden")
    }
    
    func forceShowButton() {
        isButtonForceHidden = false
        isButtonVisible = true
        print("💡 POC Promotion button force shown")
    }
    
    private func setupWebViewScrollMonitoring(browser: BrowserInterface) {
        print("🔍 Setting up webview scroll monitoring")
        
        // Try to find webview in browser hierarchy
        if let browserView = browser as? UIView {
            if let webView = findWebView(in: browserView) {
                self.webView = webView
                
                // Add scroll observer using KVO
                webView.scrollView.addObserver(
                    self, 
                    forKeyPath: "contentOffset", 
                    options: [.new, .old], 
                    context: nil
                )
                print("🟢 WebView scroll monitoring set up")
            }
        }
        
        // Alternative: Set up high-frequency position checking
        setupHighFrequencyPositionCheck()
    }
    
    private func findWebView(in view: UIView) -> WKWebView? {
        if let webView = view as? WKWebView {
            return webView
        }
        
        for subview in view.subviews {
            if let found = findWebView(in: subview) {
                return found
            }
        }
        
        return nil
    }
    
    private func setupHighFrequencyPositionCheck() {
        displayLink = CADisplayLink(target: self, selector: #selector(displayLinkFired))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    @objc private func displayLinkFired() {
        checkButtonPosition()
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "contentOffset" {
            print("🔍 Webview scroll detected, checking button position")
            DispatchQueue.main.async {
                self.checkButtonPosition()
            }
        }
    }
    
    private func checkButtonPosition() {
        guard let badgeView = self.badgeView else { return }
        
        // Get the button's frame in window coordinates
        let buttonFrame = badgeView.convert(badgeView.bounds, to: nil)
        let safeAreaInsets = getSafeAreaInsets()
        
        // Check if button conflicts with system areas
        let shouldHide = isButtonInNotchArea(
            buttonFrame: buttonFrame, 
            safeAreaInsets: safeAreaInsets
        )
        
        // Only update visibility if it changed
        UIView.animate(withDuration: 0.1) {
            badgeView.alpha = shouldHide ? 0.0 : 1.0
        }
    }
    
    private func getSafeAreaInsets() -> UIEdgeInsets {
        if let window = UIApplication.shared.windows.first {
            return window.safeAreaInsets
        }
        return UIEdgeInsets.zero
    }
    
    private func isButtonInNotchArea(buttonFrame: CGRect, safeAreaInsets: UIEdgeInsets) -> Bool {
        guard let window = UIApplication.shared.windows.first else {
            print("🔍 No window found")
            return false
        }
        
        let statusBarHeight = safeAreaInsets.top
        let hasNotch = statusBarHeight > 24
        
        
        // CRITICAL: Check if button is actually visible on screen
        // If button's Y position is negative or very small, it means it scrolled out of view
        let isButtonOffScreen = buttonFrame.minY < -10  // Button has scrolled up and out of view
        
        if isButtonOffScreen {
            return true  // Hide button when it's scrolled out of view
        }
        
        // For devices WITH notch: also check if button intersects with notch area
        if hasNotch {
            let notchHeight = statusBarHeight
            let notchArea = CGRect(x: 0, y: 0, width: window.bounds.width, height: notchHeight)
            let isInNotchArea = buttonFrame.intersects(notchArea)
            
            return isInNotchArea
        }
        
        // Device without notch and button is on screen - show it
        return false
    }
    
    
    func simulatePromotionClick(promotionId: String) {
        print("💡 POC Simulating promotion click for: \(promotionId)")
        
        
//        onPromotionClickCallback?(promotionId, mockBrowser)
    }
}


class PromotionBottomSheetViewController: UIViewController {
    
    private let promotions: [[String: Any]]
    private let listTitle: String
    private let onPromotionSelected: (String) -> Void
    
    private lazy var scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.backgroundColor = .white
        scroll.showsVerticalScrollIndicator = true
        return scroll
    }()
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    init(promotions: [[String: Any]], listTitle: String, onPromotionSelected: @escaping (String) -> Void) {
        self.promotions = promotions
        self.listTitle = listTitle
        self.onPromotionSelected = onPromotionSelected
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        
        let titleLabel = UILabel()
        titleLabel.text = listTitle
        titleLabel.font = .boldSystemFont(ofSize: 18)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        view.addSubview(scrollView)
        scrollView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        createPromotionViews()
    }
    
    private func createPromotionViews() {
        for promotion in promotions {
            let promotionView = createPromotionView(promotion: promotion)
            stackView.addArrangedSubview(promotionView)
        }
    }
    
    private func createPromotionView(promotion: [String: Any]) -> UIView {
        let cardView = UIView()
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 12
        cardView.layer.borderWidth = 2
        cardView.layer.borderColor = UIColor(red: 0.898, green: 0.906, blue: 0.922, alpha: 1.0).cgColor
        cardView.translatesAutoresizingMaskIntoConstraints = false
        
        let containerStack = UIStackView()
        containerStack.axis = .vertical
        containerStack.spacing = 12
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(containerStack)
        
        // Title container with optional time label
        let titleContainer = UIStackView()
        titleContainer.axis = .horizontal
        titleContainer.spacing = 8
        titleContainer.alignment = .center
        
        // Check for time-based labels
        if let timeLabel = createTimeLabel(for: promotion) {
            titleContainer.addArrangedSubview(timeLabel)
        }
        
        let titleLabel = UILabel()
        titleLabel.text = promotion["description"] as? String ?? "Special Offer"
        titleLabel.font = .systemFont(ofSize: 16)
        titleLabel.textColor = UIColor(red: 0.22, green: 0.259, blue: 0.322, alpha: 1.0)
        titleLabel.numberOfLines = 2
        titleLabel.lineBreakMode = .byWordWrapping
        titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        titleContainer.addArrangedSubview(titleLabel)
        
        // Bottom container with cashback, promo code, and time remaining
        let bottomStack = UIStackView()
        bottomStack.axis = .horizontal
        bottomStack.alignment = .center
        bottomStack.spacing = 8
        
        let cashbackLabel = UILabel()
        cashbackLabel.text = "2% Cashback"
        cashbackLabel.font = .systemFont(ofSize: 14)
        cashbackLabel.textColor = UIColor(red: 0.043, green: 0.447, blue: 0.675, alpha: 1.0)
        bottomStack.addArrangedSubview(cashbackLabel)
        
        // Add promo code button if available
        if let couponCode = promotion["couponCode"] as? String, !couponCode.isEmpty {
            let bulletLabel1 = createBulletLabel()
            bottomStack.addArrangedSubview(bulletLabel1)
            
            let promoButton = createPromoCodeButton(code: couponCode)
            bottomStack.addArrangedSubview(promoButton)
        }
        
        // Add time remaining if available
        if let timeRemaining = calculateTimeRemaining(promotion["endsAt"] as? String) {
            let bulletLabel2 = createBulletLabel()
            bottomStack.addArrangedSubview(bulletLabel2)
            
            let timeRemainingLabel = UILabel()
            timeRemainingLabel.text = timeRemaining
            timeRemainingLabel.font = .systemFont(ofSize: 12)
            timeRemainingLabel.textColor = UIColor(red: 0.419, green: 0.447, blue: 0.502, alpha: 1.0)
            bottomStack.addArrangedSubview(timeRemainingLabel)
        }
        
        // Spacer to push content left
        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        bottomStack.addArrangedSubview(spacer)
        
        containerStack.addArrangedSubview(titleContainer)
        containerStack.addArrangedSubview(bottomStack)
        
        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            containerStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            containerStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            containerStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        ])
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(promotionCardTapped(_:)))
        cardView.addGestureRecognizer(tapGesture)
        
        // Store the promotion ID in the view's accessibilityIdentifier
        cardView.accessibilityIdentifier = promotion["id"] as? String
        
        return cardView
    }
    
    private func createTimeLabel(for promotion: [String: Any]) -> UIView? {
        guard let startsAt = promotion["startsAt"] as? String else { return nil }
        
        let startDiff = calculateDaysDifference(startsAt)
        var timeText: String?
        
        if startDiff < 3 {
            timeText = "NEW!"
        } else if startDiff <= 7 {
            timeText = "THIS WEEK!"
        }
        
        guard let text = timeText else { return nil }
        
        let timeLabel = UILabel()
        timeLabel.text = text
        timeLabel.font = .boldSystemFont(ofSize: 12)
        timeLabel.textColor = UIColor(red: 0.016, green: 0.471, blue: 0.341, alpha: 1.0) // #047857
        timeLabel.backgroundColor = UIColor(red: 0.925, green: 0.992, blue: 0.957, alpha: 1.0) // #ECFDF5
        timeLabel.layer.cornerRadius = 4
        timeLabel.clipsToBounds = true
        timeLabel.textAlignment = .center
        
        // Add padding
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        let container = UIView()
        container.addSubview(timeLabel)
        
        NSLayoutConstraint.activate([
            timeLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),
            timeLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            timeLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
            timeLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -4)
        ])
        
        return container
    }
    
    private func createBulletLabel() -> UILabel {
        let bullet = UILabel()
        bullet.text = "•"
        bullet.font = .systemFont(ofSize: 12)
        bullet.textColor = UIColor(red: 0.419, green: 0.447, blue: 0.502, alpha: 1.0)
        return bullet
    }
    
    private func calculateDaysDifference(_ dateString: String) -> Int {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: dateString) else { return 0 }
        
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day], from: now, to: date)
        return abs(components.day ?? 0)
    }
    
    private func calculateTimeRemaining(_ endsAt: String?) -> String? {
        guard let endsAt = endsAt else { return nil }
        
        let formatter = ISO8601DateFormatter()
        guard let endDate = formatter.date(from: endsAt) else { return nil }
        
        let now = Date()
        guard endDate > now else { return nil }
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day, .hour], from: now, to: endDate)
        
        let days = components.day ?? 0
        let hours = components.hour ?? 0
        
        switch (days, hours) {
        case (let d, _) where d > 1:
            return "ends in \(d)d"
        case (1, _):
            return "ends tomorrow"
        case (0, let h) where h > 1:
            return "ends in \(h)h"
        case (0, 1):
            return "ends in 1h"
        default:
            return "ends today"
        }
    }
    
    private func createPromoCodeButton(code: String) -> UIView {
        let button = UIView()
        button.backgroundColor = UIColor(red: 0.937, green: 0.965, blue: 1.0, alpha: 1.0)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 4
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        let iconView = createSmallTagIcon()
        
        let codeLabel = UILabel()
        codeLabel.text = code
        codeLabel.font = .systemFont(ofSize: 12)
        codeLabel.textColor = UIColor(red: 0.043, green: 0.447, blue: 0.675, alpha: 1.0)
        
        stackView.addArrangedSubview(iconView)
        stackView.addArrangedSubview(codeLabel)
        button.addSubview(stackView)
        
        // Store code for reference but don't add separate tap gesture
        button.accessibilityIdentifier = code
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: button.topAnchor, constant: 6),
            stackView.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -8),
            stackView.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -6),
            button.heightAnchor.constraint(equalToConstant: 28)
        ])
        
        return button
    }
    
    
    private func createSmallTagIcon() -> UIView {
        let iconView = UIView()
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        let shapeLayer = CAShapeLayer()
        let scale: CGFloat = 0.4
        
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 7 * scale, y: 3 * scale))
        path.addLine(to: CGPoint(x: 12 * scale, y: 3 * scale))
        path.addCurve(to: CGPoint(x: 13.414 * scale, y: 3.586 * scale),
                     controlPoint1: CGPoint(x: 12.512 * scale, y: 3 * scale),
                     controlPoint2: CGPoint(x: 13.024 * scale, y: 3.195 * scale))
        path.addLine(to: CGPoint(x: 20.414 * scale, y: 10.586 * scale))
        path.addCurve(to: CGPoint(x: 20.414 * scale, y: 13.414 * scale),
                     controlPoint1: CGPoint(x: 21.195 * scale, y: 11.367 * scale),
                     controlPoint2: CGPoint(x: 21.195 * scale, y: 12.633 * scale))
        path.addLine(to: CGPoint(x: 13.414 * scale, y: 20.414 * scale))
        path.addCurve(to: CGPoint(x: 10.586 * scale, y: 20.414 * scale),
                     controlPoint1: CGPoint(x: 12.633 * scale, y: 21.195 * scale),
                     controlPoint2: CGPoint(x: 11.367 * scale, y: 21.195 * scale))
        path.addLine(to: CGPoint(x: 3.586 * scale, y: 13.414 * scale))
        path.addCurve(to: CGPoint(x: 3 * scale, y: 12 * scale),
                     controlPoint1: CGPoint(x: 3.195 * scale, y: 12.976 * scale),
                     controlPoint2: CGPoint(x: 3 * scale, y: 12.512 * scale))
        path.addLine(to: CGPoint(x: 3 * scale, y: 7 * scale))
        path.addCurve(to: CGPoint(x: 7 * scale, y: 3 * scale),
                     controlPoint1: CGPoint(x: 3 * scale, y: 4.791 * scale),
                     controlPoint2: CGPoint(x: 4.791 * scale, y: 3 * scale))
        path.close()
        
        let dotPath = UIBezierPath(ovalIn: CGRect(x: 9 * scale, y: 9 * scale, width: 2 * scale, height: 2 * scale))
        path.append(dotPath)
        
        shapeLayer.path = path.cgPath
        shapeLayer.strokeColor = UIColor(red: 0.043, green: 0.447, blue: 0.675, alpha: 1.0).cgColor
        shapeLayer.lineWidth = 1.0
        shapeLayer.lineCap = .round
        shapeLayer.lineJoin = .round
        shapeLayer.fillColor = UIColor.clear.cgColor
        
        iconView.layer.addSublayer(shapeLayer)
        
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 10),
            iconView.heightAnchor.constraint(equalToConstant: 10)
        ])
        
        return iconView
    }
    
    @objc private func promotionCardTapped(_ gesture: UITapGestureRecognizer) {
        guard let cardView = gesture.view,
              let promotionId = cardView.accessibilityIdentifier else { return }
        
        UIView.animate(withDuration: 0.1, animations: {
            cardView.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            cardView.alpha = 0.8
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                cardView.transform = .identity
                cardView.alpha = 1.0
            }
        }
        
        // Find and copy promo code if available
        if let promotion = promotions.first(where: { $0["id"] as? String == promotionId }),
           let couponCode = promotion["couponCode"] as? String, 
           !couponCode.isEmpty && !couponCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            UIPasteboard.general.string = couponCode
            print("💡 Promo code '\(couponCode)' copied to clipboard")
            PersistentToastManager.shared.showToast(message: "✓ \(couponCode) copied", duration: 2.0)
        }
        
        print("🟢 Promotion card tapped: \(promotionId)")
        onPromotionSelected(promotionId)
        dismiss(animated: true)
    }
}

class PersistentToastManager {
    static let shared = PersistentToastManager()
    
    private var currentToastWindow: UIWindow?
    
    private init() {}
    
    func showToast(message: String, duration: TimeInterval) {
        hideToast()
        
        let toastWindow = UIWindow(frame: UIScreen.main.bounds)
        toastWindow.windowLevel = UIWindow.Level.alert + 1000
        toastWindow.backgroundColor = UIColor.clear
        toastWindow.isHidden = false
        
        let toastContainer = UIView()
        toastContainer.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        toastContainer.layer.cornerRadius = 12
        toastContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = message
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        
        toastContainer.addSubview(label)
        toastWindow.addSubview(toastContainer)
        
        NSLayoutConstraint.activate([
            toastContainer.trailingAnchor.constraint(equalTo: toastWindow.trailingAnchor, constant: -20),
            toastContainer.bottomAnchor.constraint(equalTo: toastWindow.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            toastContainer.leadingAnchor.constraint(greaterThanOrEqualTo: toastWindow.leadingAnchor, constant: 40),
            
            label.topAnchor.constraint(equalTo: toastContainer.topAnchor, constant: 12),
            label.leadingAnchor.constraint(equalTo: toastContainer.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: toastContainer.trailingAnchor, constant: -16),
            label.bottomAnchor.constraint(equalTo: toastContainer.bottomAnchor, constant: -12)
        ])
        
        currentToastWindow = toastWindow
        
        toastContainer.alpha = 0
        toastContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: [], animations: {
            toastContainer.alpha = 1
            toastContainer.transform = CGAffineTransform.identity
        }, completion: nil)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            self.hideToast()
        }
    }
    
    func hideToast() {
        guard let toastWindow = currentToastWindow else { return }
        
        if let toastContainer = toastWindow.subviews.first {
            UIView.animate(withDuration: 0.2, animations: {
                toastContainer.alpha = 0
                toastContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            }) { _ in
                toastWindow.isHidden = true
                self.currentToastWindow = nil
            }
        } else {
            toastWindow.isHidden = true
            currentToastWindow = nil
        }
    }
}

// Global loader functions - temporarily here until GlobalLoaderManager.swift is properly included
private var currentGlobalLoader: UIView?

func showGlobalLoader(message: String = "Loading...", color: UIColor = UIColor(red: 0.028, green: 0.290, blue: 0.482, alpha: 1.0)) {
    print("Showing loader with message: \(message)")
    
    DispatchQueue.main.async {
        hideGlobalLoader() // Remove any existing loader
        
        guard let window = getKeyWindow() else {
            print("❌ No key window found")
            return
        }
        
        let loader = createLoaderView(message: message, color: color, window: window)
        window.addSubview(loader)
        currentGlobalLoader = loader
        print("Loader shown successfully")
    }
}

func showCopyLoader(message: String, color: UIColor = UIColor(red: 0.043, green: 0.447, blue: 0.675, alpha: 1.0)) {
    print("Showing copy loader with message: \(message)")
    
    DispatchQueue.main.async {
        hideGlobalLoader() // Remove any existing loader
        
        guard let window = getKeyWindow() else {
            print("❌ No key window found")
            return
        }
        
        let loader = createCopyLoaderView(message: message, color: color, window: window)
        window.addSubview(loader)
        currentGlobalLoader = loader
        print("Copy loader shown successfully")
    }
}

func hideGlobalLoader() {
    guard let loader = currentGlobalLoader else { return }
    
    print("Hiding loader")
    
    UIView.animate(withDuration: 0.2, animations: {
        loader.alpha = 0
    }) { _ in
        loader.removeFromSuperview()
    }
    
    currentGlobalLoader = nil
}

private func getKeyWindow() -> UIWindow? {
    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
        return windowScene.windows.first { $0.isKeyWindow }
    }
    return nil
}

private func createLoaderView(message: String, color: UIColor, window: UIWindow) -> UIView {
    // Main overlay container
    let overlay = UIView(frame: window.bounds)
    overlay.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    
    // Loader container
    let loaderContainer = UIView()
    loaderContainer.backgroundColor = .white
    loaderContainer.layer.cornerRadius = 12
    loaderContainer.layer.shadowColor = UIColor.black.cgColor
    loaderContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
    loaderContainer.layer.shadowOpacity = 0.3
    loaderContainer.layer.shadowRadius = 8
    loaderContainer.translatesAutoresizingMaskIntoConstraints = false
    
    // Activity indicator
    let activityIndicator = UIActivityIndicatorView(style: .medium)
    activityIndicator.color = color
    activityIndicator.startAnimating()
    activityIndicator.translatesAutoresizingMaskIntoConstraints = false
    
    // Message label
    let messageLabel = UILabel()
    messageLabel.text = message
    messageLabel.font = .systemFont(ofSize: 16)
    messageLabel.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
    messageLabel.textAlignment = .center
    messageLabel.translatesAutoresizingMaskIntoConstraints = false
    
    // Stack view for horizontal layout
    let stackView = UIStackView(arrangedSubviews: [activityIndicator, messageLabel])
    stackView.axis = .horizontal
    stackView.spacing = 16
    stackView.alignment = .center
    stackView.translatesAutoresizingMaskIntoConstraints = false
    
    loaderContainer.addSubview(stackView)
    overlay.addSubview(loaderContainer)
    
    NSLayoutConstraint.activate([
        loaderContainer.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
        loaderContainer.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
        
        stackView.topAnchor.constraint(equalTo: loaderContainer.topAnchor, constant: 16),
        stackView.leadingAnchor.constraint(equalTo: loaderContainer.leadingAnchor, constant: 24),
        stackView.trailingAnchor.constraint(equalTo: loaderContainer.trailingAnchor, constant: -24),
        stackView.bottomAnchor.constraint(equalTo: loaderContainer.bottomAnchor, constant: -16)
    ])
    
    // Animate in
    loaderContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
    loaderContainer.alpha = 0
    overlay.alpha = 0
    
    UIView.animate(withDuration: 0.2) {
        overlay.alpha = 1
    }
    
    UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: []) {
        loaderContainer.transform = .identity
        loaderContainer.alpha = 1
    }
    
    return overlay
}

private func createCopyLoaderView(message: String, color: UIColor, window: UIWindow) -> UIView {
    // Main overlay container
    let overlay = UIView(frame: window.bounds)
    overlay.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    
    // Copy loader container
    let loaderContainer = UIView()
    loaderContainer.backgroundColor = .white
    loaderContainer.layer.cornerRadius = 16
    loaderContainer.layer.shadowColor = UIColor.black.cgColor
    loaderContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
    loaderContainer.layer.shadowOpacity = 0.3
    loaderContainer.layer.shadowRadius = 8
    loaderContainer.translatesAutoresizingMaskIntoConstraints = false
    
    // Main container stack
    let mainStack = UIStackView()
    mainStack.axis = .vertical
    mainStack.spacing = 16
    mainStack.alignment = .center
    mainStack.translatesAutoresizingMaskIntoConstraints = false
    
    // Activity indicator
    let activityIndicator = UIActivityIndicatorView(style: .medium)
    activityIndicator.color = color
    activityIndicator.startAnimating()
    activityIndicator.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
    
    // Top message "Copying to clipboard..."
    let topMessage = UILabel()
    topMessage.text = message
    topMessage.font = .systemFont(ofSize: 16)
    topMessage.textColor = UIColor(red: 0.42, green: 0.45, blue: 0.50, alpha: 1.0) // #6B7280
    topMessage.textAlignment = .center
    
    // Promo code pill
    let promoPill = UIView()
    promoPill.backgroundColor = UIColor(red: 0.937, green: 0.965, blue: 1.0, alpha: 1.0) // #EFF6FF
    promoPill.layer.cornerRadius = 8
    promoPill.translatesAutoresizingMaskIntoConstraints = false
    
    let promoPillStack = UIStackView()
    promoPillStack.axis = .horizontal
    promoPillStack.spacing = 6
    promoPillStack.alignment = .center
    promoPillStack.translatesAutoresizingMaskIntoConstraints = false
    
    // Tag icon
    let tagIcon = createSmallTagIcon(color: color)
    
    // Extract promo code from message
    let promoCode = extractPromoCodeFromMessage(message)
    let codeLabel = UILabel()
    codeLabel.text = promoCode
    codeLabel.font = .systemFont(ofSize: 10)
    codeLabel.textColor = color
    
    promoPillStack.addArrangedSubview(tagIcon)
    promoPillStack.addArrangedSubview(codeLabel)
    promoPill.addSubview(promoPillStack)
    
    // Bottom loading text
    let loadingText = UILabel()
    loadingText.text = "Loading promotion..."
    loadingText.font = .systemFont(ofSize: 14)
    loadingText.textColor = UIColor(red: 0.61, green: 0.64, blue: 0.69, alpha: 1.0) // #9CA3AF
    loadingText.textAlignment = .center
    
    mainStack.addArrangedSubview(activityIndicator)
    mainStack.addArrangedSubview(topMessage)
    mainStack.addArrangedSubview(promoPill)
    mainStack.addArrangedSubview(loadingText)
    
    loaderContainer.addSubview(mainStack)
    overlay.addSubview(loaderContainer)
    
    NSLayoutConstraint.activate([
        loaderContainer.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
        loaderContainer.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
        
        mainStack.topAnchor.constraint(equalTo: loaderContainer.topAnchor, constant: 24),
        mainStack.leadingAnchor.constraint(equalTo: loaderContainer.leadingAnchor, constant: 32),
        mainStack.trailingAnchor.constraint(equalTo: loaderContainer.trailingAnchor, constant: -32),
        mainStack.bottomAnchor.constraint(equalTo: loaderContainer.bottomAnchor, constant: -24),
        
        promoPillStack.topAnchor.constraint(equalTo: promoPill.topAnchor, constant: 6),
        promoPillStack.leadingAnchor.constraint(equalTo: promoPill.leadingAnchor, constant: 12),
        promoPillStack.trailingAnchor.constraint(equalTo: promoPill.trailingAnchor, constant: -12),
        promoPillStack.bottomAnchor.constraint(equalTo: promoPill.bottomAnchor, constant: -6)
    ])
    
    // Animate in
    loaderContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
    loaderContainer.alpha = 0
    overlay.alpha = 0
    
    UIView.animate(withDuration: 0.2) {
        overlay.alpha = 1
    }
    
    UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: []) {
        loaderContainer.transform = .identity
        loaderContainer.alpha = 1
    }
    
    return overlay
}

private func createSmallTagIcon(color: UIColor) -> UIView {
    let iconView = UIView()
    iconView.translatesAutoresizingMaskIntoConstraints = false
    
    let shapeLayer = CAShapeLayer()
    let scale: CGFloat = 0.4
    
    let path = UIBezierPath()
    path.move(to: CGPoint(x: 7 * scale, y: 3 * scale))
    path.addLine(to: CGPoint(x: 12 * scale, y: 3 * scale))
    path.addCurve(to: CGPoint(x: 13.414 * scale, y: 3.586 * scale),
                 controlPoint1: CGPoint(x: 12.512 * scale, y: 3 * scale),
                 controlPoint2: CGPoint(x: 13.024 * scale, y: 3.195 * scale))
    path.addLine(to: CGPoint(x: 20.414 * scale, y: 10.586 * scale))
    path.addCurve(to: CGPoint(x: 20.414 * scale, y: 13.414 * scale),
                 controlPoint1: CGPoint(x: 21.195 * scale, y: 11.367 * scale),
                 controlPoint2: CGPoint(x: 21.195 * scale, y: 12.633 * scale))
    path.addLine(to: CGPoint(x: 13.414 * scale, y: 20.414 * scale))
    path.addCurve(to: CGPoint(x: 10.586 * scale, y: 20.414 * scale),
                 controlPoint1: CGPoint(x: 12.633 * scale, y: 21.195 * scale),
                 controlPoint2: CGPoint(x: 11.367 * scale, y: 21.195 * scale))
    path.addLine(to: CGPoint(x: 3.586 * scale, y: 13.414 * scale))
    path.addCurve(to: CGPoint(x: 3 * scale, y: 12 * scale),
                 controlPoint1: CGPoint(x: 3.195 * scale, y: 12.976 * scale),
                 controlPoint2: CGPoint(x: 3 * scale, y: 12.512 * scale))
    path.addLine(to: CGPoint(x: 3 * scale, y: 7 * scale))
    path.addCurve(to: CGPoint(x: 7 * scale, y: 3 * scale),
                 controlPoint1: CGPoint(x: 3 * scale, y: 4.791 * scale),
                 controlPoint2: CGPoint(x: 4.791 * scale, y: 3 * scale))
    path.close()
    
    let dotPath = UIBezierPath(ovalIn: CGRect(x: 9 * scale, y: 9 * scale, width: 2 * scale, height: 2 * scale))
    path.append(dotPath)
    
    shapeLayer.path = path.cgPath
    shapeLayer.strokeColor = color.cgColor
    shapeLayer.lineWidth = 1.0
    shapeLayer.lineCap = .round
    shapeLayer.lineJoin = .round
    shapeLayer.fillColor = UIColor.clear.cgColor
    
    iconView.layer.addSublayer(shapeLayer)
    
    NSLayoutConstraint.activate([
        iconView.widthAnchor.constraint(equalToConstant: 12),
        iconView.heightAnchor.constraint(equalToConstant: 12)
    ])
    
    return iconView
}

private func extractPromoCodeFromMessage(_ message: String) -> String {
    // Try to extract promo code from messages like "Copying SAVE10 to clipboard..."
    let words = message.split(separator: " ")
    for word in words {
        let wordStr = String(word)
        if wordStr.count >= 3 && wordStr.allSatisfy({ $0.isLetter || $0.isNumber }) && wordStr.contains(where: { $0.isLetter }) {
            return wordStr
        }
    }
    return "PROMO"
}
