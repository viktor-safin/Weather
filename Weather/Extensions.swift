//
//  Extensions.swift
//  Weather
//
//  Created by User on 03.04.2026.
//

import UIKit

// MARK: - Int extension

extension Int {
    
    var withSign: String {
        return self > 0 ? "+\(self)" : "\(self)"
    }
}

// MARK: - UILabel extension
 
extension UILabel {
    func letterSpacing(_ spacing: CGFloat) {
        if let text = self.text {
            let attributed = NSAttributedString(string: text, attributes: [.kern: spacing])
            self.attributedText = attributed
        }
    }
}

// MARK: - UIView extension

extension UIView {
    
    /// Показать view с анимацией (появление)
    func showAnimated(duration: TimeInterval = 0.5, completion: ((Bool) -> Void)? = nil) {
        self.isHidden = false
        self.alpha = 0
        UIView.animate(withDuration: duration, animations: {
            self.alpha = 1
        }, completion: completion)
    }
    
    /// Скрыть view с анимацией (исчезновение)
    func hideAnimated(duration: TimeInterval = 0.4, completion: ((Bool) -> Void)? = nil) {
        UIView.animate(withDuration: duration, animations: {
            self.alpha = 0
        }, completion: { finished in
            self.isHidden = true
            completion?(finished)
        })
    }
    
}

// MARK: - NSLayoutConstraint

extension NSLayoutConstraint {
    func with(priority: UILayoutPriority) -> NSLayoutConstraint {
        self.priority = priority
        return self
    }
}

// MARK: - String

extension String {
    
    /// Локализует строку, автоматически добавляя её в .xcstrings
    ///
    static func localized(_ text: String.LocalizationValue, arguments: CVarArg...) -> String {
        let format = String(localized: text)
        return String(format: format, arguments: arguments)
    }
    
    /// Локализует строку, автоматически добавляя её в .xcstrings
    ///
    static func localized(_ text: String.LocalizationValue) -> String  {
        return String(localized: text)
    }
    
    /// для ключей, добавленных вручную
    ///
    var localized: String {
        String(localized: String.LocalizationValue(self))
    }
    
}
