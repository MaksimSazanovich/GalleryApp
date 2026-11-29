//
//  MockUnsplashService.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation
    @testable import GalleryApp

    final class MockUnsplashService: UnsplashServiceProtocol {
        var stubbedPages: [Int: [Photo]] = [:]
        var errorToThrow: Error?
        private(set) var requestedPages: [Int] = []

        func fetchPhotos(page: Int, perPage: Int) async throws -> [Photo] {
            requestedPages.append(page)
            if let errorToThrow { throw errorToThrow }
            return stubbedPages[page] ?? []
        }

        func makeURLRequest(path: String, queryItems: [URLQueryItem]) throws -> URLRequest {
            guard let url = URL(string: "https://api.unsplash.com\(path)") else {
                throw NetworkError.invalidURL
            }
            return URLRequest(url: url)
        }
    }
