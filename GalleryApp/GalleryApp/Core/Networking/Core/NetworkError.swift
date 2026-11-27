//
//  NetworkError.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

enum NetworkError: LocalizedError, Equatable {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case transportError(Error)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Unsplash API key is missing. Check your Secrets.xcconfig configuration."
        case .invalidURL:
            return "Failed to build a valid request URL."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let statusCode):
            return Self.httpErrorMessage(for: statusCode)
        case .decodingError(let error):
            return "Failed to parse server response: \(error.localizedDescription)"
        case .transportError(let error):
            return "Network request failed: \(error.localizedDescription)"
        }
    }

    private static func httpErrorMessage(for statusCode: Int) -> String {
        switch statusCode {
        case 401:
            return "Unauthorized request. Please check your Unsplash API key."
        case 403, 429:
            return "Unsplash API rate limit exceeded. Please try again later."
        case 500...599:
            return "Server error (\(statusCode)). Please try again later."
        default:
            return "Unexpected server response (HTTP \(statusCode))."
        }
    }

    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.missingAPIKey, .missingAPIKey),
            (.invalidURL, .invalidURL),
            (.invalidResponse, .invalidResponse):
            return true

        case (let .httpError(lhsStatusCode), let .httpError(rhsStatusCode)):
            return lhsStatusCode == rhsStatusCode

        case let (.decodingError(lhsError), .decodingError(rhsError)),
            let (.transportError(lhsError), .transportError(rhsError)):
            let lhsNSError = lhsError as NSError
            let rhsNSError = rhsError as NSError

            return lhsNSError.domain == rhsNSError.domain
            && lhsNSError.code == rhsNSError.code

        default:
            return false
        }
    }
}
