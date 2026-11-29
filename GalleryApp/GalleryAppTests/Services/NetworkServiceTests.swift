//
//  NetworkServiceTests.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

@testable import GalleryApp
import XCTest

final class NetworkServiceTests: XCTestCase {
    private var sut: NetworkService!

    override func setUp() {
        super.setUp()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        sut = NetworkService(session: session)
    }

    override func tearDown() {
        MockURLProtocol.requestHandler = nil
        sut = nil
        super.tearDown()
    }

    func testRequestSuccessDecodesModel() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/test"))
        let jsonData = Data(#"{"id":"1","name":"Gallery"}"#.utf8)

        MockURLProtocol.requestHandler = { request in
            let response = try self.makeHTTPResponse(url: request.url ?? url, statusCode: 200)
            return (response, jsonData)
        }

        let result: DummyModel = try await sut.request(URLRequest(url: url))

        XCTAssertEqual(result, DummyModel(id: "1", name: "Gallery"))
    }

    func testRequestThrowsHTTPErrorOnNon2xxStatusCode() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/test"))

        MockURLProtocol.requestHandler = { request in
            let response = try self.makeHTTPResponse(url: request.url ?? url, statusCode: 404)
            return (response, Data())
        }

        do {
            let _: DummyModel = try await sut.request(URLRequest(url: url))
            XCTFail("Expected NetworkError.httpError(404)")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .httpError(statusCode: 404))
        }
    }

    func testRequestThrowsDecodingErrorOnInvalidJSON() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/test"))
        let invalidJSON = Data(#"{"wrong_key": 123}"#.utf8)

        MockURLProtocol.requestHandler = { request in
            let response = try self.makeHTTPResponse(url: request.url ?? url, statusCode: 200)
            return (response, invalidJSON)
        }

        do {
            let _: DummyModel = try await sut.request(URLRequest(url: url))
            XCTFail("Expected NetworkError.decodingError")
        } catch let error as NetworkError {
            guard case .decodingError = error else {
                XCTFail("Expected decodingError, got \(error)")
                return
            }
        }
    }

    func testRequestThrowsInvalidResponseWhenNotHTTPURLResponse() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/test"))

        MockURLProtocol.requestHandler = { request in
            let response = URLResponse(
                url: request.url ?? url,
                mimeType: nil,
                expectedContentLength: 0,
                textEncodingName: nil
            )
            return (response, Data())
        }

        do {
            let _: DummyModel = try await sut.request(URLRequest(url: url))
            XCTFail("Expected NetworkError.invalidResponse")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .invalidResponse)
        }
    }

    func testRequestThrowsTransportErrorOnSessionFailure() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/test"))
        let expectedError = URLError(.notConnectedToInternet)

        MockURLProtocol.requestHandler = { _ in
            throw expectedError
        }

        do {
            let _: DummyModel = try await sut.request(URLRequest(url: url))
            XCTFail("Expected NetworkError.transportError")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .transportError(expectedError))
        }
    }

    private func makeHTTPResponse(url: URL, statusCode: Int) throws -> HTTPURLResponse {
        try XCTUnwrap(
            HTTPURLResponse(
                url: url,
                statusCode: statusCode,
                httpVersion: nil,
                headerFields: nil
            )
        )
    }
}

private struct DummyModel: Decodable, Equatable {
    let id: String
    let name: String
}
