//
//  RootRouter.swift
//  Weather
//
//  Created by User on 02.04.2026.
//

import UIKit

// MARK: - Navigation Protocol

protocol NavigationRouterProtocol: AnyObject {
    var navigationController: UINavigationController? { get }
    
    func popToRoot(animated: Bool)
    func push(_ viewController: UIViewController, animated: Bool)
    func pop(animated: Bool)
}

extension NavigationRouterProtocol {
    func push(_ viewController: UIViewController, animated: Bool) {
        navigationController?.pushViewController(viewController, animated: animated)
    }
    
    func pop(animated: Bool) {
        navigationController?.popViewController(animated: animated)
    }
    
    func popToRoot(animated: Bool) {
        navigationController?.popToRootViewController(animated: animated)
    }
}

// MARK: - Root Router

final class RootRouter: NavigationRouterProtocol {
    
    private weak var window: UIWindow?
    private(set) weak var navigationController: UINavigationController?
    
    init(window: UIWindow?) {
        self.window = window
    }
    
    
    func presentRootViewController() {
        guard let window = window else { return }
        
        let weatherVC = WeatherRouter().makeWeatherViewController()
        let navigationController = UINavigationController(rootViewController: weatherVC)
        self.navigationController = navigationController
        
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
    }
}
