//
//  UnsplashService.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

final class UnsplashService: UnsplashServiceProtocol {

    private let networkService: NetworkServiceProtocol

    private let baseURL: URL? = URL(string: "https://api.unsplash.com")
    private let apiKey: String?

    init(networkService: NetworkServiceProtocol, apiKey: String? = AppConfig.unsplashAccessKey) {
        self.networkService = networkService
        self.apiKey = apiKey
    }

    func fetchPhotos(page: Int, perPage: Int) async throws -> [Photo] {
        let dto: [PhotoDTO] = try await networkService.request(
            makeURLRequest(
                path: "/photos",
                queryItems:
                    [
                        URLQueryItem(name: "page", value: "\(page)"),
                        URLQueryItem(name: "per_page", value: "\(perPage)")
                    ]
            )
        )

        return dto.map { $0.toDomain() }
    }

    func makeURLRequest(path: String, queryItems: [URLQueryItem]) throws -> URLRequest {

        let url = baseURL?.appending(path: path)
        guard let url = url else { throw NetworkError.invalidURL }

        var components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        components?.queryItems = queryItems

        guard let fullURL = components?.url else { throw NetworkError.invalidURL }

        var request = URLRequest(url: fullURL)
        request.httpMethod = "GET"

        guard let apiKey else { throw NetworkError.missingAPIKey }
        request.allHTTPHeaderFields = [
            "Authorization": "Client-ID \(String(describing: apiKey))",
            "Accept-Version": "v1"
        ]

        return request
    }
}
