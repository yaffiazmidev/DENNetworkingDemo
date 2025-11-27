//
//  SceneDelegate.swift
//  DENNetworkingDemo
//
//  Created by DENAZMI on 25/11/25.
//

import UIKit
import DENNetworking

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    lazy var httpClient: HTTPClient = {
        return makeHTTPClient().httpClient
    }()
    
    lazy var authHTTPClient: HTTPClient = {
        return makeHTTPClient().authHTTPClient
    }()
    
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        setRootViewController(windowScene, to: makeNowPlayingViewController())
    }

    func sceneDidDisconnect(_ scene: UIScene) {}

    func sceneDidBecomeActive(_ scene: UIScene) {}

    func sceneWillResignActive(_ scene: UIScene) {}

    func sceneWillEnterForeground(_ scene: UIScene) {}

    func sceneDidEnterBackground(_ scene: UIScene) {}
}

extension SceneDelegate {
    func setRootViewController(_ windowScene: UIWindowScene, to viewController: UIViewController) {
        window = UIWindow(windowScene: windowScene)
        let navigationController = UINavigationController(rootViewController: viewController)
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }

    func makeNowPlayingViewController() -> NowPlayingViewController {
        let router = NowPlayingRouter()
        let presenter = NowPlayingPresenter()
        let worker = NowPlayingWorker(apiService: DENNetworkService(client: authHTTPClient))
        let interactor = NowPlayingInteractor(presenter: presenter, worker: worker)
        let controller = NowPlayingViewController(interactor: interactor, router: router)
        
        presenter.viewController = controller
        router.viewController = controller
        return controller
    }
    
    func makeHTTPClient() -> (httpClient: HTTPClient, authHTTPClient: AuthenticatedHTTPClient) {
        
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 10.0
        configuration.timeoutIntervalForResource = 10.0
        configuration.httpMaximumConnectionsPerHost = 10
        
        let httpClient = URLSessionHTTPClient(session: URLSession(configuration: configuration))
        
        let config = ApiDataNetworkConfig(
            baseURL: AppConfig.apiBaseURL,
            headers: ["application/json": "Content-Type"],
            queryParameters: [
                "api_key": AppConfig.apiKey,
                "language": NSLocale.preferredLanguages.first ?? "en"
            ]
        )
        
        let authHTTPClient = AuthenticatedHTTPClient(decoratee: httpClient, config: config)
        
        return (httpClient, authHTTPClient)
    }
}

