//
//  MockNetworkService.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation
@testable import GalleryApp

final class MockNetworkService: NetworkServiceProtocol {

    var result: Result<Any, Error> = .failure(NetworkError.invalidResponse)
    private(set) var lastRequest: URLRequest?

    func request<T>(_ urlRequest: URLRequest) async throws -> T where T: Decodable {
        lastRequest = urlRequest

        switch result {
        case .success(let value):
            guard let typedValue = value as? T else {
                throw NetworkError.decodingError(
                    NSError(domain: "MockNetworkService", code: -1)
                )
            }
            return typedValue
        case .failure(let error):
            throw error
        }
    }
}
