//
//  UnsplashServiceProtocol.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

protocol UnsplashServiceProtocol {
    func fetchPhotos(page: Int, perPage: Int) async throws -> [Photo]
    func makeURLRequest(path: String, queryItems: [URLQueryItem]) throws -> URLRequest
}
