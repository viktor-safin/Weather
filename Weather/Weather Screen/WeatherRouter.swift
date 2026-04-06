//
//  WeatherRouter.swift
//  Weather
//
//  Created by User on 04.04.2026.
//

import UIKit

// MARK: - Router Protocol

protocol WeatherRouterProtocol: AnyObject {
    func openSettings()
}

// MARK: - Router

final class WeatherRouter: WeatherRouterProtocol {

    weak var viewController: UIViewController?
    
    func makeWeatherViewController() -> UIViewController {
        let service    = WeatherService()
        let viewModel  = WeatherViewModel(service: service, router:  self)
        let controller = WeatherViewController(viewModel: viewModel)
        viewController = controller
        return controller
    }
    
    deinit {
        print("\(String(describing: Self.self)) DEINIT")
    }

    func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
