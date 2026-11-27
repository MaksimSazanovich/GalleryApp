//
//  NetworkServiceProtocol.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

protocol NetworkServiceProtocol {
    func request<T: Decodable>(_ urlRequest: URLRequest) async throws -> T
}
