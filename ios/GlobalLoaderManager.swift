import Foundation
import UIKit

class GlobalLoaderManager {
    
    static let shared = GlobalLoaderManager()
    
    private var currentLoader: UIView?
    
    private init() {}
    
    func showLoader(message: String = "Loading...", color: UIColor = UIColor(red: 0.028, green: 0.290, blue: 0.482, alpha: 1.0)) {
        print("Showing loader with message: \(message)")
        
        DispatchQueue.main.async { [weak self] in
            self?.hideLoader() // Remove any existing loader
            
            guard let window = self?.getKeyWindow() else {
                print("❌ No key window found")
                return
            }
            
            let loader = self?.createLoaderView(message: message, color: color)
            if let loader = loader {
                window.addSubview(loader)
                self?.currentLoader = loader
                print("Loader shown successfully")
            }
        }
    }
    
    func showCopyLoader(message: String, color: UIColor = UIColor(red: 0.043, green: 0.447, blue: 0.675, alpha: 1.0)) {
        print("Showing copy loader with message: \(message)")
        
        DispatchQueue.main.async { [weak self] in
            self?.hideLoader() // Remove any existing loader
            
            guard let window = self?.getKeyWindow() else {
                print("❌ No key window found")
                return
            }
            
            let loader = self?.createCopyLoaderView(message: message, color: color)
            if let loader = loader {
                window.addSubview(loader)
                self?.currentLoader = loader
                print("Copy loader shown successfully")
            }
        }
    }
    
    func hideLoader() {
        guard let loader = currentLoader else { return }
        
        print("Hiding loader")
        
        UIView.animate(withDuration: 0.2, animations: {
            loader.alpha = 0
        }) { _ in
            loader.removeFromSuperview()
        }
        
        currentLoader = nil
    }
    
    private func getKeyWindow() -> UIWindow? {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            return windowScene.windows.first { $0.isKeyWindow }
        }
        return nil
    }
    
    private func createLoaderView(message: String, color: UIColor) -> UIView {
        guard let window = getKeyWindow() else {
            return UIView()
        }
        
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
    
    private func createCopyLoaderView(message: String, color: UIColor) -> UIView {
        guard let window = getKeyWindow() else {
            return UIView()
        }
        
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
        
        // Top message
        let topMessage = UILabel()
        topMessage.text = message
        topMessage.font = .systemFont(ofSize: 16, weight: .bold)
        topMessage.textColor = color
        topMessage.textAlignment = .center
        
        // Promo code pill
        let promoPill = UIView()
        promoPill.backgroundColor = UIColor(red: 0.890, green: 0.949, blue: 1.0, alpha: 1.0)
        promoPill.layer.cornerRadius = 8
        promoPill.translatesAutoresizingMaskIntoConstraints = false
        
        let promoPillStack = UIStackView()
        promoPillStack.axis = .horizontal
        promoPillStack.spacing = 6
        promoPillStack.alignment = .center
        promoPillStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Tag icon
        let tagIcon = UIView()
        tagIcon.backgroundColor = color
        tagIcon.layer.cornerRadius = 2
        tagIcon.translatesAutoresizingMaskIntoConstraints = false
        
        // Extract promo code from message
        let promoCode = extractPromoCodeFromMessage(message)
        let codeLabel = UILabel()
        codeLabel.text = promoCode
        codeLabel.font = .systemFont(ofSize: 14, weight: .bold)
        codeLabel.textColor = color
        
        promoPillStack.addArrangedSubview(tagIcon)
        promoPillStack.addArrangedSubview(codeLabel)
        promoPill.addSubview(promoPillStack)
        
        // Bottom loading text
        let loadingText = UILabel()
        loadingText.text = "Loading promotion..."
        loadingText.font = .systemFont(ofSize: 14)
        loadingText.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
        loadingText.textAlignment = .center
        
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
            
            promoPillStack.topAnchor.constraint(equalTo: promoPill.topAnchor, constant: 8),
            promoPillStack.leadingAnchor.constraint(equalTo: promoPill.leadingAnchor, constant: 12),
            promoPillStack.trailingAnchor.constraint(equalTo: promoPill.trailingAnchor, constant: -12),
            promoPillStack.bottomAnchor.constraint(equalTo: promoPill.bottomAnchor, constant: -8),
            
            tagIcon.widthAnchor.constraint(equalToConstant: 12),
            tagIcon.heightAnchor.constraint(equalToConstant: 12)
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
}