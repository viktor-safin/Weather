//
//  WeatherViewModel.swift
//  Weather
//
//  Created by User on 04.04.2026.
//

import UIKit.UIApplication
import Combine

// MARK: - ViewModel

final class WeatherViewModel {

    // MARK: - State
    enum State {
        case loading
        case loaded(WeatherData)
        case error(String)
    }

    // MARK: - Output
    @Published private(set) var state: State = .loading
    // (callbacks для ViewController)
    var onLocationDenied: (() -> Void)?

    // MARK: - Private
    private(set) var locationState: LocationState = .unknown

    private let service: WeatherServiceProtocol
    private let router: WeatherRouterProtocol
    
    private var isLoading = false
    
    init(service: WeatherServiceProtocol,
         router:  WeatherRouterProtocol) {
        self.service = service
        self.router  = router
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
       
        print("\(String(describing: Self.self)) DEINIT")
    }
    
    @objc
    private func appDidBecomeActive() {
        loadWeather()
    }

    // MARK: - Public

    func loadWeather() {
        guard !isLoading else { return }
        isLoading = true
        
        state = .loading

        Task { @MainActor in
            defer { isLoading = false }
            
            do {
                let (response, locState) = try await service.fetchWeather()
                locationState = locState
                
                printResponse(response, locState)

                let data = response.toWeatherData()
                state = .loaded(data)

                // Уведомляем если геолокация запрещена
                if locState == .denied {
                    onLocationDenied?()
                }
            } catch {
                print("Fetch ERROR: \(error.localizedDescription)")
                state = .error((String.localized("Something went wrong. Please try again.")))
            }
        }
    }
    
    private func printResponse(_ response: WeatherResponse, _ locState: LocationState) {
        print("\nLocation state: \(locState)")
        print("📍 \(response.location.name), \(response.location.country)")
        print("🌡️ Сейчас: \(response.current.tempC)°C, \(response.current.condition.text)")

        for day in response.forecast.forecastday {
            print("📅 \(day.date): \(day.day.mintempC)°–\(day.day.maxtempC)°C, дождь \(day.day.dailyChanceOfRain)%")
        }
    }

    func openSettings() {
        router.openSettings()
    }
}
