import Foundation
import UIKit
import Button

class PurchasePathExtensionCustom: NSObject, PurchasePathExtension {
    
    var headerTitle: String?
    var headerSubtitle: String?
    var headerTitleColor: UIColor?
    var headerSubtitleColor: UIColor?
    var headerBackgroundColor: UIColor?
    var headerTintColor: UIColor?
    var footerBackgroundColor: UIColor?
    var footerTintColor: UIColor?
    
    var exitConfirmationEnabled: Bool = false
    var exitConfirmationTitle: String?
    var exitConfirmationMessage: String?
    var stayButtonLabel: String?
    var leaveButtonLabel: String?
    
    private var promotionManager: PromotionManager?
    var closeOnPromotionClick: Bool = true
    
    var promotionBadgeLabel: String?
    var promotionListTitle: String?
    var promotionBadgeFontSize: CGFloat = 11.0
    
    private var promotionClickCallback: ((String, BrowserInterface?) -> Void)?
    
    init(options: NSDictionary) {
        super.init()
        self.headerTitle = options["headerTitle"] as? String
        self.headerSubtitle = options["headerSubtitle"] as? String
        
        print("🔍 DEBUG: Received color options:")
        print("  headerTitleColor: \(options["headerTitleColor"] as? String ?? "nil")")
        print("  headerSubtitleColor: \(options["headerSubtitleColor"] as? String ?? "nil")")
        print("  headerBackgroundColor: \(options["headerBackgroundColor"] as? String ?? "nil")")
        print("  headerTintColor: \(options["headerTintColor"] as? String ?? "nil")")
        print("  footerBackgroundColor: \(options["footerBackgroundColor"] as? String ?? "nil")")
        print("  footerTintColor: \(options["footerTintColor"] as? String ?? "nil")")
        
        self.headerTitleColor = (options["headerTitleColor"] as? String).flatMap { UIColor(hex: $0) }
        self.headerSubtitleColor = (options["headerSubtitleColor"] as? String).flatMap { UIColor(hex: $0) }
        self.headerBackgroundColor = (options["headerBackgroundColor"] as? String).flatMap { UIColor(hex: $0) }
        self.headerTintColor = (options["headerTintColor"] as? String).flatMap { UIColor(hex: $0) }
        self.footerBackgroundColor = (options["footerBackgroundColor"] as? String).flatMap { UIColor(hex: $0) }
        self.footerTintColor = (options["footerTintColor"] as? String).flatMap { UIColor(hex: $0) }
        
        if let exitConfirmationConfig = options["exitConfirmation"] as? NSDictionary {
            self.exitConfirmationEnabled = exitConfirmationConfig["enabled"] as? Bool ?? false
            self.exitConfirmationTitle = exitConfirmationConfig["title"] as? String
            self.exitConfirmationMessage = exitConfirmationConfig["message"] as? String
            self.stayButtonLabel = exitConfirmationConfig["stayButtonLabel"] as? String
            self.leaveButtonLabel = exitConfirmationConfig["leaveButtonLabel"] as? String
        }
        
        self.closeOnPromotionClick = options["closeOnPromotionClick"] as? Bool ?? true
        
        self.promotionBadgeLabel = options["promotionBadgeLabel"] as? String
        self.promotionListTitle = options["promotionListTitle"] as? String
        self.promotionBadgeFontSize = options["promotionBadgeFontSize"] as? CGFloat ?? 11.0
        
        if let promotionData = options["promotionData"] as? NSDictionary {
            self.promotionManager = PromotionManager(
                promotionData: promotionData,
                onPromotionClickCallback: { [weak self] promotionId, browser in
                    self?.promotionClickCallback?(promotionId, browser)
                },
                badgeLabel: self.promotionBadgeLabel,
                listTitle: self.promotionListTitle,
                badgeFontSize: self.promotionBadgeFontSize
            )
        }
    }
    
    func setPromotionClickCallback(_ callback: @escaping (String, BrowserInterface?) -> Void) {
        self.promotionClickCallback = callback
        promotionManager?.setOnPromotionClickCallback(callback)
    }
    
    func closeBrowserIfNeeded(_ browser: BrowserInterface) {
        if closeOnPromotionClick {
            browser.dismiss()
        }
    }
    
    
    func hidePromotionButton() {
        promotionManager?.hideButton()
    }
    
    func showPromotionButton() {
        promotionManager?.showButton()
    }
    
    func updatePromotionButtonPosition() {
        promotionManager?.updateButtonPosition()
    }
    
    func debugPromotionButtonPosition() {
        promotionManager?.debugCheckPosition()
    }
    
    func forceHidePromotionButton() {
        promotionManager?.forceHideButton()
    }
    
    func forceShowPromotionButton() {
        promotionManager?.forceShowButton()
    }
    
    
    func browserDidInitialize(_ browser: BrowserInterface) {
        print("🟢 ButtonSDK browserDidInitialize")
        
        browser.header.title.text = self.headerTitle
        browser.header.subtitle.text = self.headerSubtitle
        
        print("🔍 DEBUG: Setting header colors:")
        print("  headerTitleColor: \(self.headerTitleColor?.description ?? "nil")")
        print("  headerSubtitleColor: \(self.headerSubtitleColor?.description ?? "nil")")
        print("  headerBackgroundColor: \(self.headerBackgroundColor?.description ?? "nil")")
        print("  headerTintColor: \(self.headerTintColor?.description ?? "nil")")
        print("  footerBackgroundColor: \(self.footerBackgroundColor?.description ?? "nil")")
        print("  footerTintColor: \(self.footerTintColor?.description ?? "nil")")
        
        browser.header.title.color = self.headerTitleColor
        browser.header.subtitle.color = self.headerSubtitleColor
        browser.header.backgroundColor = self.headerBackgroundColor
        browser.header.tintColor = self.headerTintColor
        browser.footer.backgroundColor = self.footerBackgroundColor
        browser.footer.tintColor = self.footerTintColor
        
        promotionManager?.setupPromotionsBadge(for: browser)
        promotionManager?.showPendingPromoCodeToast()
        
        // Hide global loader
        hideGlobalLoader()
    }
    
    func browser(_ browser: BrowserInterface, didNavigateTo page: BrowserPage) {
        print("🟢 ButtonSDK didNavigateTo - URL loaded")
    }
    
    func browser(_ browser: BrowserInterface, didNavigateToProduct page: ProductPage) {
        print("🟢 ButtonSDK didNavigateToProduct - URL loaded")
    }
    
    func browser(_ browser: BrowserInterface, didNavigateToPurchase page: PurchasePage) {
        print("🟢 ButtonSDK didNavigateToPurchase - URL loaded")
    }
    
    func browserDidClose() {
        print("🟢 ButtonSDK browserDidClose")
    }
    
    func shouldCloseBrowser(_ browser: BrowserInterface) -> Bool {
        print("🟢 ButtonSDK shouldCloseBrowser called, exitConfirmationEnabled: \(exitConfirmationEnabled)")
        
        if exitConfirmationEnabled {
            print("🔍 DEBUG: About to call showExitConfirmationAlert")
            showExitConfirmationAlert(browser: browser)
            print("🔍 DEBUG: showExitConfirmationAlert called, returning false")
            return false
        }
        print("🔍 DEBUG: exitConfirmation disabled, returning true")
        return true
    }
    
    private func showExitConfirmationAlert(browser: BrowserInterface) {
        print("🔍 DEBUG: showExitConfirmationAlert method called")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            print("🔍 DEBUG: Finding top view controller")
            
            if let topVC = self.getTopViewController() {
                print("🔍 DEBUG: Found top view controller: \(type(of: topVC))")
                
                let alertVC = SimpleAlertViewController(
                    title: self.exitConfirmationTitle ?? "Exit Confirmation",
                    message: self.exitConfirmationMessage ?? "Are you sure you want to leave?",
                    stayButtonTitle: self.stayButtonLabel ?? "Stay",
                    leaveButtonTitle: self.leaveButtonLabel ?? "Leave",
                    window: nil
                ) { shouldLeave in
                    print("🔍 DEBUG: Alert completion called with shouldLeave: \(shouldLeave)")
                    if shouldLeave {
                        browser.dismiss()
                    }
                }
                
                alertVC.modalPresentationStyle = .overFullScreen
                alertVC.modalTransitionStyle = .crossDissolve
                
                topVC.present(alertVC, animated: true) {
                    print("🟢 Alert presented successfully over top view controller")
                }
            } else {
                print("❌ No top view controller found")
                browser.dismiss()
            }
        }
    }
    
    private func getTopViewController() -> UIViewController? {
        print("🔍 DEBUG: getTopViewController called")
        
        if let keyWindow = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }),
           let rootVC = keyWindow.rootViewController {
            print("🔍 DEBUG: Found key window with root VC: \(type(of: rootVC))")
            return findTopViewController(from: rootVC)
        }
        
        if let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first,
           let rootVC = window.rootViewController {
            print("🔍 DEBUG: Found first window with root VC: \(type(of: rootVC))")
            return findTopViewController(from: rootVC)
        }
        
        print("❌ DEBUG: No suitable window found")
        return nil
    }
    
    private func findTopViewController(from viewController: UIViewController) -> UIViewController {
        print("🔍 DEBUG: findTopViewController from: \(type(of: viewController))")
        
        if let presented = viewController.presentedViewController {
            print("🔍 DEBUG: Found presented VC: \(type(of: presented))")
            return findTopViewController(from: presented)
        }
        
        if let nav = viewController as? UINavigationController,
           let visible = nav.visibleViewController {
            print("🔍 DEBUG: Found nav visible VC: \(type(of: visible))")
            return findTopViewController(from: visible)
        }
        
        if let tab = viewController as? UITabBarController,
           let selected = tab.selectedViewController {
            print("🔍 DEBUG: Found tab selected VC: \(type(of: selected))")
            return findTopViewController(from: selected)
        }
        
        print("🔍 DEBUG: Returning current VC: \(type(of: viewController))")
        return viewController
    }
    
}


class SimpleAlertViewController: UIViewController {
    
    private let titleText: String
    private let messageText: String
    private let stayButtonTitle: String
    private let leaveButtonTitle: String
    private let completion: (Bool) -> Void
    private weak var window: UIWindow?
    
    init(title: String, message: String, stayButtonTitle: String, leaveButtonTitle: String, window: UIWindow?, completion: @escaping (Bool) -> Void) {
        self.titleText = title
        self.messageText = message
        self.stayButtonTitle = stayButtonTitle
        self.leaveButtonTitle = leaveButtonTitle
        self.window = window
        self.completion = completion
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("🔍 DEBUG: SimpleAlertViewController viewDidLoad called")
        setupSimpleAlert()
        print("🔍 DEBUG: SimpleAlertViewController setupSimpleAlert completed")
    }
    
    private func setupSimpleAlert() {
        print("🔍 DEBUG: Setting up exit confirmation modal")
        
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        
        let backgroundTap = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        view.addGestureRecognizer(backgroundTap)
        
        let modalView = UIView()
        modalView.backgroundColor = .white
        modalView.layer.cornerRadius = 12
        modalView.layer.shadowColor = UIColor.black.cgColor
        modalView.layer.shadowOffset = CGSize(width: 0, height: 4)
        modalView.layer.shadowOpacity = 0.3
        modalView.layer.shadowRadius = 8
        modalView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(modalView)
        
        let titleLabel = UILabel()
        titleLabel.text = titleText
        titleLabel.font = .boldSystemFont(ofSize: 20)
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        modalView.addSubview(titleLabel)
        
        let messageLabel = UILabel()
        messageLabel.text = messageText
        messageLabel.font = .systemFont(ofSize: 14)
        messageLabel.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.lineBreakMode = .byWordWrapping
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        modalView.addSubview(messageLabel)
        
        let buttonStackView = UIStackView()
        buttonStackView.axis = .horizontal
        buttonStackView.distribution = .fillEqually
        buttonStackView.spacing = 10
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        modalView.addSubview(buttonStackView)
        
        let stayButton = UIButton(type: .custom)
        stayButton.setTitle(stayButtonTitle, for: .normal)
        stayButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        stayButton.setTitleColor(UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0), for: .normal)
        stayButton.backgroundColor = .white
        stayButton.layer.borderWidth = 1.0
        stayButton.layer.borderColor = UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0).cgColor
        stayButton.layer.cornerRadius = 8
        stayButton.addTarget(self, action: #selector(stayTapped), for: .touchUpInside)
        
        stayButton.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        stayButton.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        
        buttonStackView.addArrangedSubview(stayButton)
        
        let leaveButton = UIButton(type: .custom)
        leaveButton.setTitle(leaveButtonTitle, for: .normal)
        leaveButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        leaveButton.setTitleColor(.white, for: .normal)
        leaveButton.backgroundColor = UIColor(red: 0.027, green: 0.290, blue: 0.482, alpha: 1.0)
        leaveButton.layer.cornerRadius = 8
        leaveButton.addTarget(self, action: #selector(leaveTapped), for: .touchUpInside)
        
        leaveButton.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        leaveButton.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        
        buttonStackView.addArrangedSubview(leaveButton)
        
        let horizontalSeparator = UIView()
        horizontalSeparator.backgroundColor = .separator
        horizontalSeparator.translatesAutoresizingMaskIntoConstraints = false
        modalView.addSubview(horizontalSeparator)
        
        NSLayoutConstraint.activate([
            modalView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modalView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            modalView.widthAnchor.constraint(equalToConstant: 350),
            
            titleLabel.topAnchor.constraint(equalTo: modalView.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: modalView.leadingAnchor, constant: 40),
            titleLabel.trailingAnchor.constraint(equalTo: modalView.trailingAnchor, constant: -40),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            messageLabel.leadingAnchor.constraint(equalTo: modalView.leadingAnchor, constant: 40),
            messageLabel.trailingAnchor.constraint(equalTo: modalView.trailingAnchor, constant: -40),
            
            horizontalSeparator.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 24),
            horizontalSeparator.leadingAnchor.constraint(equalTo: modalView.leadingAnchor),
            horizontalSeparator.trailingAnchor.constraint(equalTo: modalView.trailingAnchor),
            horizontalSeparator.heightAnchor.constraint(equalToConstant: 0.5),
            
            buttonStackView.topAnchor.constraint(equalTo: horizontalSeparator.bottomAnchor, constant: 16),
            buttonStackView.leadingAnchor.constraint(equalTo: modalView.leadingAnchor, constant: 30),
            buttonStackView.trailingAnchor.constraint(equalTo: modalView.trailingAnchor, constant: -30),
            buttonStackView.bottomAnchor.constraint(equalTo: modalView.bottomAnchor, constant: -20),
            buttonStackView.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        modalView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        modalView.alpha = 0
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseOut) {
            modalView.transform = .identity
            modalView.alpha = 1
        }
    }
    
    @objc private func stayTapped() {
        print("🔍 Stay button tapped")
        animateOut { [weak self] in
            self?.dismiss(animated: false) {
                self?.completion(false)
            }
        }
    }
    
    @objc private func leaveTapped() {
        print("🔍 Leave button tapped")
        animateOut { [weak self] in
            self?.dismiss(animated: false) {
                self?.completion(true)
            }
        }
    }
    
    @objc private func backgroundTapped() {
        print("🔍 Background tapped - defaults to stay")
        animateOut { [weak self] in
            self?.dismiss(animated: false) {
                self?.completion(false)
            }
        }
    }
    
    @objc private func buttonTouchDown(_ button: UIButton) {
        UIView.animate(withDuration: 0.1) {
            button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            button.alpha = 0.8
        }
    }
    
    @objc private func buttonTouchUp(_ button: UIButton) {
        UIView.animate(withDuration: 0.1) {
            button.transform = .identity
            button.alpha = 1.0
        }
    }
    
    private func animateOut(completion: @escaping () -> Void) {
        guard let modalView = view.subviews.first(where: { $0.backgroundColor == .white }) else {
            completion()
            return
        }
        
        UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseIn) {
            modalView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            modalView.alpha = 0
            self.view.backgroundColor = UIColor.black.withAlphaComponent(0)
        } completion: { _ in
            completion()
        }
    }
}

extension UIColor {
    convenience init?(hex: String) {
        let r, g, b, a: CGFloat
        
        if hex.hasPrefix("#") {
            let start = hex.index(hex.startIndex, offsetBy: 1)
            let hexColor = String(hex[start...])
            
            if hexColor.count == 6 {
                let scanner = Scanner(string: hexColor)
                var hexNumber: UInt64 = 0
                
                if scanner.scanHexInt64(&hexNumber) {
                    r = CGFloat((hexNumber & 0xff0000) >> 16) / 255
                    g = CGFloat((hexNumber & 0x00ff00) >> 8) / 255
                    b = CGFloat(hexNumber & 0x0000ff) / 255
                    a = 1.0
                    
                    self.init(red: r, green: g, blue: b, alpha: a)
                    return
                }
            }
        }
        
        return nil
    }
}