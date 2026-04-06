//
//  WeatherViewController.swift
//  Weather
//
//  Created by User on 02.04.2026.
//

import UIKit
import Combine

final class WeatherViewController: UIViewController {

    // MARK: - UI
    private let scrollView   = UIScrollView()
    private let contentView  = UIView()
    private let gradientLayer = CAGradientLayer()

    private let cityLabel        = UILabel()
    private let temperatureLabel = UILabel()
    private let conditionLabel   = UILabel()
    private let rangeLabel       = UILabel()

    private let hourlyCard       = WeatherCardView(title: String.localized("weather.title.hourly"))
    private let hourlyCollectionView: UICollectionView
    private var hourlyData: [HourlyWeather] = []

    private let dailyCard      = WeatherCardView(title: String.localized("weather.title.daily"))
    private let dailyStackView = UIStackView()
    private let detailsGrid    = UIStackView()

    private let loadingView = LoadingView()
    private let errorView   = ErrorView()

    // Баннер "геолокация запрещена"
    private let locationBanner = LocationBannerView()

    // Кнопка обновить (в хедере)
    private let refreshButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "arrow.2.circlepath"), for: .normal)
        b.tintColor = .white.withAlphaComponent(0.5)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let viewModel: WeatherViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init

    init(viewModel: WeatherViewModel) {
        self.viewModel = viewModel

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 4
        layout.sectionInset = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        hourlyCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupBackground()
        setupScrollView()
        setupHeader()
        setupHourlyCard()
        setupDailyCard()
        setupDetailsGrid()
        setupLoadingView()
        setupErrorView()
        setupLocationBanner()
        setupConstraints()
        bindViewModel()

        navigationController?.setNavigationBarHidden(true, animated: false)

        viewModel.loadWeather()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    // MARK: - Bind ViewModel

    private func bindViewModel() {
        // State
        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .loading:
                    self.showLoading()
                    
                case .loaded(let data):
                    self.configure(with: data)
                    self.showContent()
                    self.viewModel.locationState == .denied
                        ? self.locationBanner.showAnimated()
                        : self.locationBanner.hideAnimated()
                    
                case .error(let msg):
                    self.showError(msg)
                }
            }
            .store(in: &cancellables)
        
        // Location banner
        viewModel.onLocationDenied = { [weak self] in
            self?.locationBanner.showAnimated()
        }
    }

    // MARK: - Setup

    private func setupBackground() {
        gradientLayer.colors = [
            UIColor(red: 0.11, green: 0.25, blue: 0.48, alpha: 1).cgColor,
            UIColor(red: 0.18, green: 0.42, blue: 0.69, alpha: 1).cgColor,
            UIColor(red: 0.29, green: 0.62, blue: 0.83, alpha: 1).cgColor,
            UIColor(red: 0.49, green: 0.72, blue: 0.85, alpha: 1).cgColor,
        ]
        gradientLayer.locations   = [0, 0.35, 0.7, 1]
        gradientLayer.startPoint  = CGPoint(x: 0.3, y: 0)
        gradientLayer.endPoint    = CGPoint(x: 0.7, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func setupScrollView() {
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 40, right: 0)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
    }

    private func setupHeader() {
        cityLabel.font          = .systemFont(ofSize: 34, weight: .medium)
        cityLabel.textColor     = .white
        cityLabel.textAlignment = .center

        temperatureLabel.font          = .systemFont(ofSize: 96, weight: .thin)
        temperatureLabel.textColor     = .white
        temperatureLabel.textAlignment = .center

        conditionLabel.font          = .systemFont(ofSize: 20, weight: .regular)
        conditionLabel.textColor     = UIColor.white.withAlphaComponent(0.9)
        conditionLabel.textAlignment = .center

        rangeLabel.font          = .systemFont(ofSize: 17, weight: .regular)
        rangeLabel.textColor     = UIColor.white.withAlphaComponent(0.75)
        rangeLabel.textAlignment = .center

        refreshButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)

        [cityLabel, temperatureLabel, conditionLabel, rangeLabel, refreshButton].forEach {
            contentView.addSubview($0)
        }
    }

    private func setupHourlyCard() {
        hourlyCollectionView.backgroundColor = .clear
        hourlyCollectionView.showsHorizontalScrollIndicator = false
        hourlyCollectionView.dataSource = self
        hourlyCollectionView.delegate   = self
        hourlyCollectionView.register(HourlyCell.self,  forCellWithReuseIdentifier: HourlyCell.id)
        hourlyCollectionView.register(DividerCell.self, forCellWithReuseIdentifier: DividerCell.id)
        hourlyCollectionView.translatesAutoresizingMaskIntoConstraints = false
        hourlyCollectionView.heightAnchor.constraint(equalToConstant: 106).isActive = true
        hourlyCard.addContent(hourlyCollectionView)
        contentView.addSubview(hourlyCard)
    }

    private func setupDailyCard() {
        dailyStackView.axis    = .vertical
        dailyStackView.spacing = 0
        dailyCard.addContent(dailyStackView)
        contentView.addSubview(dailyCard)
    }

    private func setupDetailsGrid() {
        detailsGrid.axis    = .vertical
        detailsGrid.spacing = 10

        let row1 = makeRow()
        let row2 = makeRow()
        detailsGrid.addArrangedSubview(row1)
        detailsGrid.addArrangedSubview(row2)
        contentView.addSubview(detailsGrid)
    }

    private func makeRow() -> UIStackView {
        let row = UIStackView()
        row.axis         = .horizontal
        row.spacing      = 10
        row.distribution = .fillEqually
        return row
    }

    private func setupLoadingView() {
        view.addSubview(loadingView)
    }

    private func setupErrorView() {
        errorView.onRetry = { [weak self] in
            self?.viewModel.loadWeather()
        }
        view.addSubview(errorView)
    }

    private func setupLocationBanner() {
        locationBanner.isHidden = true
        locationBanner.onSettingsTapped = { [weak self] in
            self?.viewModel.openSettings()
        }
        contentView.addSubview(locationBanner)
    }

    // MARK: - Constraints

    private func setupConstraints() {
        [scrollView, contentView, cityLabel, temperatureLabel, conditionLabel,
         rangeLabel, hourlyCard, dailyCard, detailsGrid,
         loadingView, errorView, locationBanner
        ].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -10)
                .with(priority: .defaultHigh),
            contentView.widthAnchor.constraint(lessThanOrEqualToConstant: 450), // для iPad

            // Refresh button
            refreshButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            refreshButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            refreshButton.widthAnchor.constraint(equalToConstant: 20),
            refreshButton.heightAnchor.constraint(equalToConstant: 20),

            // Header
            cityLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            cityLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            temperatureLabel.topAnchor.constraint(equalTo: cityLabel.bottomAnchor),
            temperatureLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            conditionLabel.topAnchor.constraint(equalTo: temperatureLabel.bottomAnchor, constant: -4),
            conditionLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            rangeLabel.topAnchor.constraint(equalTo: conditionLabel.bottomAnchor, constant: 4),
            rangeLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            // Cards
            hourlyCard.topAnchor.constraint(equalTo: rangeLabel.bottomAnchor, constant: 20),
            hourlyCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            hourlyCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            dailyCard.topAnchor.constraint(equalTo: hourlyCard.bottomAnchor, constant: 12),
            dailyCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            dailyCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            detailsGrid.topAnchor.constraint(equalTo: dailyCard.bottomAnchor, constant: 12),
            detailsGrid.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            detailsGrid.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            detailsGrid.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),

            // Loading / Error
            loadingView.topAnchor.constraint(equalTo: view.topAnchor),
            loadingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            errorView.topAnchor.constraint(equalTo: view.topAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            // Location banner
            locationBanner.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            locationBanner.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            locationBanner.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
        ])
    }

    // MARK: - Actions

    @objc
    private func refreshTapped() {
        viewModel.loadWeather()
    }

    // MARK: - State transitions

    private func showLoading() {
        UIView.animate(withDuration: 0.3) {
            self.loadingView.alpha  = 1
            self.errorView.alpha    = 0
            self.scrollView.alpha   = 0
        }
    }

    private func showContent() {
        UIView.animate(withDuration: 0.3) {
            self.loadingView.alpha  = 0
            self.errorView.alpha    = 0
            self.scrollView.alpha   = 1
        }
    }

    private func showError(_ message: String) {
        errorView.configure(message: message)
        UIView.animate(withDuration: 0.3) {
            self.loadingView.alpha  = 0
            self.errorView.alpha    = 1
            self.scrollView.alpha   = 0
        }
    }

    // MARK: - Configure

    private func configure(with data: WeatherData) {
        cityLabel.text        = data.city
        temperatureLabel.text = "\(data.temperature.withSign)°"
        conditionLabel.text   = data.condition
        rangeLabel.text       = String.localized("weather.temperature.range \(data.high.withSign) \(data.low.withSign)")
        
        hourlyData = data.hourly
        hourlyCollectionView.reloadData()

        dailyStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (i, day) in data.daily.enumerated() {
            dailyStackView.addArrangedSubview(DailyRowView(data: day))
            if i < data.daily.count - 1 {
                let sep = UIView()
                sep.backgroundColor = UIColor.white.withAlphaComponent(0.15)
                sep.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
                dailyStackView.addArrangedSubview(sep)
            }
        }
        
        let windUnit = String.localized("weather.units.kmh")
        let visibilityUnit = String.localized("weather.units.km")

        let detailItems = [
            ("💧", String.localized("weather_detail.humidity"),    "\(data.humidity)%",           data.humidityDesc),
            ("💨", String.localized("weather_detail.wind"),        "\(data.windSpeed) \(windUnit)", data.windDir),
            ("👁", String.localized("weather_detail.visibility"),  "\(data.visibility) \(visibilityUnit)", data.visibilityDesc),
            ("🌡", String.localized("weather_detail.feels_like"),  "\(data.feelsLike.withSign)°", data.feelsLikeDesc),
        ]

        let rows  = detailsGrid.arrangedSubviews.compactMap { $0 as? UIStackView }
        let pairs = [(0, 1), (2, 3)]
        for (ri, (i1, i2)) in pairs.enumerated() {
            guard ri < rows.count else { continue }
            let row = rows[ri]
            row.arrangedSubviews.forEach { $0.removeFromSuperview() }
            for idx in [i1, i2] {
                let d = detailItems[idx]
                row.addArrangedSubview(DetailCardView(emoji: d.0, label: d.1, value: d.2, subtitle: d.3))
            }
        }
    }
}

// MARK: - UICollectionViewDataSource

extension WeatherViewController: UICollectionViewDataSource {
    func collectionView(_ cv: UICollectionView, numberOfItemsInSection s: Int) -> Int {
        hourlyData.count
    }

    func collectionView(_ cv: UICollectionView, cellForItemAt ip: IndexPath) -> UICollectionViewCell {
        let item = hourlyData[ip.item]
        if item.isTomorrow && item.time == "—" {
            return cv.dequeueReusableCell(withReuseIdentifier: DividerCell.id, for: ip) as! DividerCell
        }
        let cell = cv.dequeueReusableCell(withReuseIdentifier: HourlyCell.id, for: ip) as! HourlyCell
        cell.configure(with: item)
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension WeatherViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ cv: UICollectionView, layout: UICollectionViewLayout, sizeForItemAt ip: IndexPath) -> CGSize {
        let item = hourlyData[ip.item]
        if item.isTomorrow && item.time == "—" { return CGSize(width: 1,  height: 80) }
        return CGSize(width: 56, height: 80)
    }
}
