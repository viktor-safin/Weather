//
//  WeatherService.swift
//  Weather
//
//  Created by User on 02.04.2026.
//

import CoreLocation

// MARK: - Errors

enum WeatherError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case apiError(Int, String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:                       return "Invalid URL request"
        case .networkError(let error):          return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):         return "Parsing error: \(error.localizedDescription)"
        case .apiError(let code, let msg):      return "API error \(code): \(msg)"
        }
    }
}

// Cостояние геолокации для UI
enum LocationState: Equatable {
    case unknown
    case granted
    case denied      // пользователь отказал
    case fallback    // используем Москву (выкл. на устройстве / ошибка)
}

// MARK: - Protocol

protocol WeatherServiceProtocol {
    func fetchWeather() async throws -> (WeatherResponse, LocationState)
    func fetchWeather(lat: Double, lon: Double, days: Int) async throws -> WeatherResponse
    func fetchWeather(city: String, days: Int) async throws -> WeatherResponse
}

// MARK: - Service

final class WeatherService: NSObject, WeatherServiceProtocol {

    private enum Config {
        static let apiKey      = "fa8b3df74d4042b9aa7135114252304"
        static let baseURL     = "https://api.weatherapi.com/v1/forecast.json"
        static let defaultCity = "Moscow"
        static let defaultDays = 3
    }

    private let locationManager = CLLocationManager()
    private var locationContinuation:   CheckedContinuation<CLLocation, Error>?
    private var permissionContinuation: CheckedContinuation<CLAuthorizationStatus, Never>?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    

    func fetchWeather() async throws -> (WeatherResponse, LocationState) {
        let status = await requestPermissionIfNeeded()

        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            do {
                let location = try await requestLocationOnce()
                let response = try await fetchWeather(
                    lat:  location.coordinate.latitude,
                    lon:  location.coordinate.longitude,
                    days: Config.defaultDays
                )
                return (response, .granted)
            } catch {
                // GPS не сработал — тихий fallback
                print("📍 Ошибка GPS → \(Config.defaultCity)")
                let response = try await fetchWeather(city: Config.defaultCity)
                return (response, .fallback)
            }

        case .denied, .restricted:
            // Пользователь явно отказал
            let response = try await fetchWeather(city: Config.defaultCity)
            return (response, .denied)

        case .notDetermined:
            // Не должны сюда попасть после requestPermissionIfNeeded
            let response = try await fetchWeather(city: Config.defaultCity)
            return (response, .fallback)

        @unknown default:
            let response = try await fetchWeather(city: Config.defaultCity)
            return (response, .fallback)
        }
    }

    // MARK: - Прямые вызовы

    func fetchWeather(lat: Double, lon: Double, days: Int = Config.defaultDays) async throws -> WeatherResponse {
        try await performRequest(query: "\(lat),\(lon)", days: days)
    }

    func fetchWeather(city: String, days: Int = Config.defaultDays) async throws -> WeatherResponse {
        try await performRequest(query: city, days: days)
    }

    // MARK: - Permission

    private func requestPermissionIfNeeded() async -> CLAuthorizationStatus {
        guard CLLocationManager.locationServicesEnabled() else {
            return .denied
        }
        let current = locationManager.authorizationStatus
        guard current == .notDetermined else { return current }

        return await withCheckedContinuation { continuation in
            self.permissionContinuation = continuation
            locationManager.requestWhenInUseAuthorization()
        }
    }

    // MARK: - Location

    private func requestLocationOnce() async throws -> CLLocation {
        try await withCheckedThrowingContinuation { continuation in
            guard locationContinuation == nil else {
                continuation.resume(throwing: NSError(domain: "WeatherService", code: -1))
                return
            }
            locationContinuation = continuation
            locationManager.requestLocation()
        }
    }

    // MARK: - Request

    private func performRequest(query: String, days: Int) async throws -> WeatherResponse {
        let langCode = Locale.current.language.languageCode?.identifier ?? "en"
        
        var components         = URLComponents(string: Config.baseURL)
        components?.queryItems = [
            URLQueryItem(name: "key",    value: Config.apiKey),
            URLQueryItem(name: "q",      value: query),
            URLQueryItem(name: "days",   value: "\(days)"),
            URLQueryItem(name: "lang",   value: langCode),
        ]

        guard let url = components?.url else { throw WeatherError.invalidURL }

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch {
            throw WeatherError.networkError(error)
        }

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            let message = parseAPIError(from: data) ?? String.localized("error.unknown")
            throw WeatherError.apiError(http.statusCode, message)
        }

        do {
            return try JSONDecoder().decode(WeatherResponse.self, from: data)
        } catch {
            throw WeatherError.decodingError(error)
        }
    }

    private func parseAPIError(from data: Data) -> String? {
        struct APIErrorBody: Decodable {
            struct APIError: Decodable { let message: String }
            let error: APIError
        }
        return try? JSONDecoder().decode(APIErrorBody.self, from: data).error.message
    }
}

// MARK: - CLLocationManagerDelegate

extension WeatherService: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        guard status != .notDetermined else { return }
        permissionContinuation?.resume(returning: status)
        permissionContinuation = nil
    }

    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        locationContinuation?.resume(returning: location)
        locationContinuation = nil
    }

    func locationManager(_ manager: CLLocationManager,
                         didFailWithError error: Error) {
        locationContinuation?.resume(throwing: error)
        locationContinuation = nil
    }
}
