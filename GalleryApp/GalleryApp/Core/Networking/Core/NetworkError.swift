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
        case .transportError(let error):
            if let urlError = error as? URLError, urlError.code == .notConnectedToInternet {
                return "No internet connection. Please check your network and try again."
            }
            return "Oops! Something went wrong while loading photos. Please try again."
        case .httpError(let statusCode):
            switch statusCode {
            case 403, 429:
                return "Too many requests right now. Please wait a moment and try again."
            case 500...599:
                return "The server is temporarily unavailable. Please try again later."
            default:
                return "Oops! Something went wrong while loading photos. Please try again."
            }
        case .missingAPIKey, .invalidURL, .invalidResponse, .decodingError:
            return "Oops! Something went wrong while loading photos. Please try again."
        }
    }

    var debugDescription: String? {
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
