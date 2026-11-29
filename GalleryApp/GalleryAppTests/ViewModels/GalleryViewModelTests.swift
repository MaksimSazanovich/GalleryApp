//
//  GalleryViewModelTests.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

@testable import GalleryApp
import XCTest

@MainActor
final class GalleryViewModelTests: XCTestCase {
    private var mockService: MockUnsplashService!
    private var mockRepository: MockFavouritesRepository!
    private var sut: GalleryViewModel!
    
    override func setUp() {
        super.setUp()
        mockService = MockUnsplashService()
        mockRepository = MockFavouritesRepository()
        sut = GalleryViewModel(
            unsplashService: mockService,
            favouritesRepository: mockRepository
        )
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        mockService = nil
        super.tearDown()
    }
    
    func testLoadPhotosSuccessSetsLoadedStateAndMarksFavourites() async {
        mockRepository.send([makePhoto(id: "1")])
        mockService.stubbedPages[1] = [makePhoto(id: "1"), makePhoto(id: "2")]
        
        await sut.loadPhotos()
        
        XCTAssertEqual(mockService.requestedPages, [1])
        guard case let .loaded(photos) = sut.state else {
            XCTFail("Expected .loaded state, got \(sut.state)")
            return
        }
        XCTAssertEqual(photos.map(\.id), ["1", "2"])
        XCTAssertTrue(photos[0].isFavourite)
        XCTAssertFalse(photos[1].isFavourite)
    }
    
    func testLoadPhotosEmptySetsEmptyState() async {
        mockService.stubbedPages[1] = []
        
        await sut.loadPhotos()
        
        XCTAssertEqual(sut.state, .empty)
    }
    
    func testLoadPhotosFailureSetsFailedState() async {
        let error = NetworkError.httpError(statusCode: 500)
        mockService.errorToThrow = error
        
        await sut.loadPhotos()
        
        XCTAssertEqual(sut.state, .failed(error))
    }
    
    func testPaginationLoadsNextPageAndFiltersDuplicates() async {
        mockService.stubbedPages[1] = [makePhoto(id: "1")]
        mockService.stubbedPages[2] = [makePhoto(id: "1"), makePhoto(id: "2")]
        
        await sut.loadPhotos()
        await sut.loadPhotos()
        
        XCTAssertEqual(mockService.requestedPages, [1, 2])
        guard case let .loaded(photos) = sut.state else {
            XCTFail("Expected .loaded state")
            return
        }
        XCTAssertEqual(photos.map(\.id), ["1", "2"])
    }
    
    func testRefreshPhotosResetsToFirstPage() async {
        mockService.stubbedPages[1] = [makePhoto(id: "1")]
        mockService.stubbedPages[2] = [makePhoto(id: "2")]
        
        await sut.loadPhotos()
        await sut.loadPhotos()
        
        mockService.stubbedPages[1] = [makePhoto(id: "3")]
        await sut.refreshPhotos()
        
        XCTAssertEqual(mockService.requestedPages, [1, 2, 1])
        guard case let .loaded(photos) = sut.state else {
            XCTFail("Expected .loaded state")
            return
        }
        XCTAssertEqual(photos.map(\.id), ["3"])
    }
    
    func testToggleFavouriteAddsAndRemovesFromRepository() async {
        mockService.stubbedPages[1] = [makePhoto(id: "1")]
        await sut.loadPhotos()
        
        sut.toggleFavourite(at: 0)
        XCTAssertEqual(mockRepository.addedPhotos.map(\.id), ["1"])
        
        sut.toggleFavourite(at: 0)
        XCTAssertEqual(mockRepository.removedIDs, ["1"])
    }
    
    func testDidSelectPhotoTriggersDetailRoute() async {
        mockService.stubbedPages[1] = [makePhoto(id: "1"), makePhoto(id: "2")]
        await sut.loadPhotos()
        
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
    
    private func makePhoto(id: String) -> Photo {
        Photo(
            id: id,
            title: "Photo \(id)",
            description: nil,
            thumbURL: nil,
            imageURL: nil,
            width: 100,
            height: 100,
            isFavourite: false
        )
    }
}
