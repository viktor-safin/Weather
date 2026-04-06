//
//  WeatherSubviews.swift
//  Weather
//
//  Created by User on 02.04.2026.
//

import UIKit
import SnapKit

// MARK: - WeatherCardView
 
final class WeatherCardView: UIView {
    
    private let titleLabel = UILabel()
    private let stack = UIStackView()
 
    init(title: String) {
        super.init(frame: .zero)
        backgroundColor = UIColor.white.withAlphaComponent(0.15)
        layer.cornerRadius = 16
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.white.withAlphaComponent(0.25).cgColor
 
        titleLabel.text = title.uppercased()
        titleLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        titleLabel.textColor = UIColor.white.withAlphaComponent(0.65)
        titleLabel.letterSpacing(0.6)
 
        stack.axis = .vertical
        stack.spacing = 0
 
        addSubview(titleLabel)
        addSubview(stack)
 
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.horizontalEdges.equalToSuperview().inset(14)
        }

        stack.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(0)
            make.horizontalEdges.bottom.equalToSuperview().inset(0)
        }
    }
 
    func addContent(_ view: UIView) {
        stack.addArrangedSubview(view)
        view.translatesAutoresizingMaskIntoConstraints = false
    }
 
    required init?(coder: NSCoder) { fatalError() }
}
 
// MARK: - HourlyCell
 
final class HourlyCell: UICollectionViewCell {
    static let id = "HourlyCell"
 
    private let timeLabel = UILabel()
    private let iconLabel = UILabel()
    private let tempLabel = UILabel()
    private let tomorrowLabel = UILabel()
 
    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 12
 
        tomorrowLabel.font = .systemFont(ofSize: 9, weight: .medium)
        tomorrowLabel.textColor = UIColor.white.withAlphaComponent(0.5)
        tomorrowLabel.textAlignment = .center
        tomorrowLabel.text = String.localized("tomorrow")
 
        timeLabel.font = .systemFont(ofSize: 12, weight: .medium)
        timeLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        timeLabel.textAlignment = .center
 
        iconLabel.font = .systemFont(ofSize: 22)
        iconLabel.textAlignment = .center
 
        tempLabel.font = .systemFont(ofSize: 15, weight: .medium)
        tempLabel.textColor = .white
        tempLabel.textAlignment = .center
 
        let stack = UIStackView(arrangedSubviews: [tomorrowLabel, timeLabel, iconLabel, tempLabel])
        stack.axis = .vertical
        stack.spacing = 5
        stack.alignment = .center
 
        contentView.addSubview(stack)
        stack.snp.makeConstraints {
            $0.centerY.equalTo(contentView)
            $0.leading.trailing.equalTo(contentView)
        }
    }
 
    func configure(with item: HourlyWeather) {
        timeLabel.text = item.time
        iconLabel.text = item.icon
        tempLabel.text = "\(item.temperature.withSign)°"
        tomorrowLabel.isHidden = !item.isTomorrow
    }
 
    required init?(coder: NSCoder) { fatalError() }
}
 
// MARK: - DividerCell
 
final class DividerCell: UICollectionViewCell {
    static let id = "DividerCell"
 
    override init(frame: CGRect) {
        super.init(frame: frame)
        let line = UIView()
        line.backgroundColor = UIColor.white.withAlphaComponent(0.7)
        contentView.addSubview(line)
        line.snp.makeConstraints { make in
            make.width.equalTo(0.5)
            make.centerX.equalTo(contentView)
            make.verticalEdges.equalTo(contentView).inset(12)
        }
    }
    required init?(coder: NSCoder) { fatalError() }
}
 

// MARK: - DailyRowView
 
final class DailyRowView: UIView {
    
    init(data: DailyWeather) {
        super.init(frame: .zero)
 
        let dayLabel = UILabel()
        dayLabel.text = data.day
        dayLabel.font = .systemFont(ofSize: 16, weight: .medium)
        dayLabel.textColor = .white
        dayLabel.adjustsFontSizeToFitWidth = true
        dayLabel.minimumScaleFactor = 0.5
        dayLabel.numberOfLines = 1
        dayLabel.lineBreakMode = .byTruncatingTail
        
        let iconLabel = UILabel()
        iconLabel.text = data.icon
        iconLabel.font = .systemFont(ofSize: 20)
        iconLabel.textAlignment = .center
        iconLabel.setContentHuggingPriority(.required, for: .horizontal)
 
        let lowLabel = UILabel()
        lowLabel.text = "\(data.low.withSign)°"
        lowLabel.font = .systemFont(ofSize: 16, weight: .medium)
        lowLabel.textColor = UIColor.white.withAlphaComponent(0.5)
        lowLabel.textAlignment = .right
        lowLabel.setContentHuggingPriority(.required, for: .horizontal)
 
        let barBgView = GradientBarView(fillPercent: data.fillPercent)
 
        let highLabel = UILabel()
        highLabel.text = "\(data.high.withSign)°" 
        highLabel.font = .systemFont(ofSize: 16, weight: .medium)
        highLabel.textColor = .white
        highLabel.setContentHuggingPriority(.required, for: .horizontal)
 
        let tempStack = UIStackView(arrangedSubviews: [lowLabel, barBgView, highLabel])
        tempStack.axis = .horizontal
        tempStack.spacing = 6
        tempStack.alignment = .center
        tempStack.setContentHuggingPriority(.defaultLow, for: .horizontal)
 
        let mainStack = UIStackView(arrangedSubviews: [dayLabel, iconLabel, tempStack])
        mainStack.axis = .horizontal
        mainStack.alignment = .center
        mainStack.spacing = 8
        mainStack.distribution = .fill
 
        addSubview(mainStack)
 
        // mainStack
        mainStack.snp.makeConstraints { make in
            make.verticalEdges.equalToSuperview().inset(10)
            make.horizontalEdges.equalToSuperview().inset(14)
        }

        // Лейблы с шириной
        dayLabel.snp.makeConstraints { $0.width.equalTo(70) }
        iconLabel.snp.makeConstraints { $0.width.equalTo(30) }
        lowLabel.snp.makeConstraints { $0.width.equalTo(40) }
        highLabel.snp.makeConstraints { $0.width.equalTo(40) }

        // Bar background
        barBgView.snp.makeConstraints { $0.height.equalTo(6) }
    }
 
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - GradientBarView
 
final class GradientBarView: UIView {
    private let gradient = CAGradientLayer()
    private let fillPercent: CGFloat
 
    init(fillPercent: CGFloat) {
        self.fillPercent = fillPercent
        super.init(frame: .zero)
        backgroundColor = UIColor.white.withAlphaComponent(0.2)
        
        clipsToBounds = true
 
        gradient.colors = [
            UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1).cgColor,
            UIColor(red: 1.0, green: 0.45, blue: 0.1, alpha: 1).cgColor,
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        
        layer.addSublayer(gradient)
    }
 
    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradient.frame = CGRect(x: 0, y: 0, width: bounds.width * fillPercent, height: bounds.height)
        CATransaction.commit()
        
        gradient.cornerRadius = bounds.height / 2
        layer.cornerRadius = bounds.height / 2
    }
 
    required init?(coder: NSCoder) { fatalError() }
}
 
// MARK: - DetailCardView
 
final class DetailCardView: UIView {
    init(emoji: String, label: String, value: String, subtitle: String) {
        super.init(frame: .zero)
 
        backgroundColor = UIColor.white.withAlphaComponent(0.15)
        layer.cornerRadius = 14
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
 
        let emojiLabel = UILabel()
        emojiLabel.text = "\(emoji) " + "\(label)".uppercased()
        emojiLabel.font = .systemFont(ofSize: 11, weight: .medium)
        emojiLabel.textColor = UIColor.white.withAlphaComponent(0.65)
 
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 22, weight: .regular)
        valueLabel.textColor = .white
 
        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = .systemFont(ofSize: 12)
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.65)
        subtitleLabel.setContentHuggingPriority(.defaultLow, for: .vertical)
        subtitleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        subtitleLabel.preferredMaxLayoutWidth = UIScreen.main.bounds.width / 2 - 60
        
        let stack = UIStackView(arrangedSubviews: [emojiLabel, valueLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 3
        stack.alignment = .top
        addSubview(stack)
        
        stack.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(12)
            make.bottom.lessThanOrEqualToSuperview().inset(12)
            make.horizontalEdges.equalToSuperview().inset(14)
        }
    }
    required init?(coder: NSCoder) { fatalError() }
}
 
// MARK: - LoadingView
 
final class LoadingView: UIView {
    private let spinner = UIActivityIndicatorView(style: .large)
    private let label = UILabel()
 
    override init(frame: CGRect) {
        super.init(frame: .zero)
        backgroundColor = UIColor(red: 0.11, green: 0.25, blue: 0.48, alpha: 0.85)
        alpha = 0
 
        spinner.color = .white
        spinner.startAnimating()
 
        label.text = String.localized("Loading the weather...")
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.font = .systemFont(ofSize: 17, weight: .medium)
        label.textAlignment = .center
 
        let stack = UIStackView(arrangedSubviews: [spinner, label])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .center
 
        addSubview(stack)
        stack.snp.makeConstraints {
            $0.centerX.centerY.equalToSuperview()
        }
    }
    required init?(coder: NSCoder) { fatalError() }
}
 
// MARK: - ErrorView
 
final class ErrorView: UIView {
    var onRetry: (() -> Void)?
    private let messageLabel = UILabel()
 
    override init(frame: CGRect) {
        super.init(frame: .zero)
        backgroundColor = UIColor(red: 0.11, green: 0.25, blue: 0.48, alpha: 0.85)
        alpha = 0
 
        let iconLabel = UILabel()
        iconLabel.text = "⛅"
        iconLabel.font = .systemFont(ofSize: 56)
        iconLabel.textAlignment = .center
 
        let titleLabel = UILabel()
        titleLabel.text = String.localized("error.no_data")
        titleLabel.font = .systemFont(ofSize: 20, weight: .medium)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
 
        messageLabel.font = .systemFont(ofSize: 15)
        messageLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
 
        var config = UIButton.Configuration.filled()
        config.title = String.localized("error.retry")
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var a = attrs
            a.font = .systemFont(ofSize: 16, weight: .medium)
            return a
        }
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 24, bottom: 10, trailing: 24)
        config.baseBackgroundColor = UIColor.white.withAlphaComponent(0.2)
        config.baseForegroundColor = .white
        config.background.cornerRadius = 20
        config.background.strokeColor = UIColor.white.withAlphaComponent(0.4)
        config.background.strokeWidth = 0.5

        let retryButton = UIButton(configuration: config)
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
 
        let stack = UIStackView(arrangedSubviews: [iconLabel, titleLabel, messageLabel, retryButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
 
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -32),
        ])
    }
 
    func configure(message: String) {
        messageLabel.text = message
    }
 
    @objc private func retryTapped() {
        onRetry?()
    }
 
    required init?(coder: NSCoder) { fatalError() }
}
 
final class LocationBannerView: UIView {

    var onSettingsTapped: (() -> Void)?

    private let icon    = UILabel()
    private let label   = UILabel()
    private let button  = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        backgroundColor    = UIColor.clear.withAlphaComponent(0.45)
        layer.cornerRadius = 14
        layer.masksToBounds = true

        // Blur
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .regular))
        blur.translatesAutoresizingMaskIntoConstraints = false
        insertSubview(blur, at: 0)

        icon.text     = "📍"
        icon.font     = .systemFont(ofSize: 16)

        label.text          = String.localized("location.disabled")
        label.font          = .systemFont(ofSize: 13)
        label.textColor     = UIColor.white.withAlphaComponent(0.85)

        button.setTitle(String.localized("settings"), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        button.tintColor        = .systemYellow
        button.addTarget(self, action: #selector(tapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [icon, label, UIView(), button])
        stack.axis      = .horizontal
        stack.spacing   = 8
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            blur.topAnchor.constraint(equalTo: topAnchor),
            blur.leadingAnchor.constraint(equalTo: leadingAnchor),
            blur.trailingAnchor.constraint(equalTo: trailingAnchor),
            blur.bottomAnchor.constraint(equalTo: bottomAnchor),

            stack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
        ])
    }

    @objc private func tapped() { onSettingsTapped?() }
}
