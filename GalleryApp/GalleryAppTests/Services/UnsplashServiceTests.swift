//
//  UnsplashServiceTests.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

@testable import GalleryApp
import XCTest

final class UnsplashServiceTests: XCTestCase {
    
    func testMakeURLRequestThrowsErrorWhenAPIKeyIsMissing() {
        // Arrange
        let sut = UnsplashService(
            networkService: MockNetworkService(),
            apiKey: nil
        )
        
        // Act
        do {
            _ = try sut.makeURLRequest(
                path: "/photos",
                queryItems: []
            )
            
            XCTFail("Expected missingAPIKey error")
        } catch let error as NetworkError {
            // Assert
            XCTAssertEqual(error, .missingAPIKey)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testMakeURLRequestBuildsValidURLAndHeaders() throws {
        // Arrange
        let sut = UnsplashService(
            networkService: MockNetworkService(),
            apiKey: "test-api-key"
        )
        let queryItems = [
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "per_page", value: "30")
        ]
        
        // Act
        let request = try sut.makeURLRequest(path: "/photos", queryItems: queryItems)
        
        // Assert
        XCTAssertEqual(request.httpMethod, "GET")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Client-ID test-api-key")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept-Version"), "v1")
        XCTAssertEqual(request.url?.scheme, "https")
        XCTAssertEqual(request.url?.host(), "api.unsplash.com")
        XCTAssertEqual(request.url?.path(), "/photos")
        XCTAssertTrue(request.url?.query()?.contains("page=1") == true)
        XCTAssertTrue(request.url?.query()?.contains("per_page=30") == true)
    }
    
    func testFetchPhotosMapsDTOToDomain() async throws {
        // Arrange
        let mockNetwork = MockNetworkService()
        let dto = PhotoDTO(
            id: "abc123",
            description: "Mountain view",
            altDescription: "Snowy peak",
            shortDescription: "Mountain",
            urls: PhotoURLsDTO(
                regular: "https://example.com/regular.jpg",
                thumb: "https://example.com/thumb.jpg",
            ),
            width: 4000,
            height: 3000
        )
        mockNetwork.result = .success([dto])
        
        let sut = UnsplashService(networkService: mockNetwork, apiKey: "test-api-key")
        
        // Act
        let photos = try await sut.fetchPhotos(page: 2, perPage: 15)
        
        // Assert
        XCTAssertEqual(photos.count, 1)
        XCTAssertEqual(photos.first?.id, "abc123")
        XCTAssertEqual(photos.first?.title, "Mountain")
        XCTAssertEqual(photos.first?.description, "Mountain view")
        XCTAssertEqual(photos.first?.thumbURL?.absoluteString, "https://example.com/thumb.jpg")
        XCTAssertEqual(photos.first?.imageURL?.absoluteString, "https://example.com/regular.jpg")
        XCTAssertTrue(mockNetwork.lastRequest?.url?.query()?.contains("page=2") == true)
        XCTAssertTrue(mockNetwork.lastRequest?.url?.query()?.contains("per_page=15") == true)
    }
    
    func testFetchPhotosUsesDefaultPerPage30() async throws {
        // Arrange
        let mockNetwork = MockNetworkService()
        mockNetwork.result = .success([PhotoDTO]())
        
        let sut = UnsplashService(networkService: mockNetwork, apiKey: "test-api-key")
        
        // Act
        _ = try await sut.fetchPhotos(page: 1)
        
        // Assert
        XCTAssertTrue(mockNetwork.lastRequest?.url?.query()?.contains("per_page=30") == true)
    }
    
    func testFetchPhotosPropagatesNetworkError() async {
        // Arrange
        let mockNetwork = MockNetworkService()
        mockNetwork.result = .failure(NetworkError.httpError(statusCode: 401))
        
        let sut = UnsplashService(networkService: mockNetwork, apiKey: "test-api-key")
        
        // Act & Assert
        do {
            _ = try await sut.fetchPhotos(page: 1, perPage: 30)
            XCTFail("Expected NetworkError.httpError(401)")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .httpError(statusCode: 401))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
