//
//  FavouritesViewModelTests.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

@testable import GalleryApp
import XCTest

final class FavouritesViewModelTests: XCTestCase {
    private var mockRepository: MockFavouritesRepository!
    private var sut: FavouritesViewModel!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockFavouritesRepository()
        sut = FavouritesViewModel(favouritesRepository: mockRepository)
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func testInitSetsEmptyStateWhenRepositoryIsEmpty() {
        XCTAssertTrue(sut.photos.isEmpty)
        guard case .empty = sut.state else {
            XCTFail("Expected .empty state, got \(sut.state)")
            return
        }
    }
    
    func testRepositoryUpdatePopulatesPhotosAndSetsLoadedState() {
        let photos = [makePhoto(id: "1"), makePhoto(id: "2")]
        
        mockRepository.send(photos)
        
        XCTAssertEqual(sut.photos.map(\.id), ["1", "2"])
        guard case .loaded = sut.state else {
            XCTFail("Expected .loaded state, got \(sut.state)")
            return
        }
    }
    
    func testLoadPhotosSetsFailedStateWhenRepositoryThrows() {
        mockRepository.errorToThrow = NSError(domain: "TestError", code: -1)
        
        sut.loadPhotos()
        
        guard case .failed = sut.state else {
            XCTFail("Expected .failed state, got \(sut.state)")
            return
        }
    }
    
    func testRemoveFavouriteDeletesPhotoAndUpdatesState() {
        mockRepository.send([makePhoto(id: "1"), makePhoto(id: "2")])
        
        sut.removeFavourite(at: 0)
        
        XCTAssertEqual(mockRepository.removedIDs, ["1"])
        XCTAssertEqual(sut.photos.map(\.id), ["2"])
        guard case .loaded = sut.state else {
            XCTFail("Expected .loaded state, got \(sut.state)")
            return
        }
    }
    
    func testDidSelectPhotoTriggersDetailRoute() {
        let photos = [makePhoto(id: "1"), makePhoto(id: "2")]
        mockRepository.send(photos)
        
        var routedScreen: Screen?
        sut.onRoute = { routedScreen = $0 }
        
        sut.didSelectPhoto(at: 1)
        
        guard case let .detail(routedPhotos, index) = routedScreen else {
            XCTFail("Expected .detail route")
            return
        }
        XCTAssertEqual(routedPhotos.map(\.id), ["1", "2"])
        XCTAssertEqual(index, 1)
    }
    
    func testLoadPhotosSuccessSetsLoadedAndEmptyStates() {
            mockRepository.stubbedPhotos = [makePhoto(id: "1")]
            sut.loadPhotos()

            XCTAssertEqual(sut.photos.map(\.id), ["1"])
            guard case .loaded = sut.state else {
                XCTFail("Expected .loaded state")
                return
            }

            mockRepository.stubbedPhotos = []
            sut.loadPhotos()

            XCTAssertTrue(sut.photos.isEmpty)
            guard case .empty = sut.state else {
                XCTFail("Expected .empty state")
                return
            }
        }

        func testOnRetryReloadsPhotos() {
            mockRepository.errorToThrow = NSError(domain: "TestError", code: -1)
            sut.loadPhotos()

            mockRepository.errorToThrow = nil
            mockRepository.stubbedPhotos = [makePhoto(id: "1")]
            sut.onRetry()

            XCTAssertEqual(sut.photos.map(\.id), ["1"])
            guard case .loaded = sut.state else {
                XCTFail("Expected .loaded state")
                return
            }
        }

        func testRemoveFavouriteHandlesRepositoryError() {
            mockRepository.send([makePhoto(id: "1")])
            mockRepository.errorToThrow = NSError(domain: "TestError", code: -1)

            sut.removeFavourite(at: 0)

            XCTAssertEqual(sut.photos.map(\.id), ["1"])
        }
    
    private func makePhoto(id: String) -> Photo {
        Photo(
            id: id,
            title: "Photo \(id)",
            description: nil,
            thumbURL: nil,
            imageURL: nil,
            width: 100,
            height: 100,
            isFavourite: true
        )
    }
}
