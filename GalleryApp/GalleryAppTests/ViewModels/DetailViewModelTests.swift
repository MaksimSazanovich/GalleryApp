//
//  DetailViewModelTests.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

@testable import GalleryApp
import XCTest

@MainActor
final class DetailViewModelTests: XCTestCase {
    private var mockRepository: MockFavouritesRepository!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockFavouritesRepository()
    }
    
    override func tearDown() {
        mockRepository = nil
        super.tearDown()
    }
    
    func testInitSetsInitialPhotoAndIndex() {
        let photos = [makePhoto(id: "1"), makePhoto(id: "2")]
        let sut = DetailViewModel(photos: photos, index: 1, favouritesRepository: mockRepository)
        
        XCTAssertEqual(sut.index, 1)
        XCTAssertEqual(sut.currentPhoto.id, "2")
    }
    
    func testDidMoveUpdatesIndexAndCurrentPhoto() {
        let photos = [makePhoto(id: "1"), makePhoto(id: "2")]
        let sut = DetailViewModel(photos: photos, index: 0, favouritesRepository: mockRepository)
        
        sut.didMove(to: 1)
        
        XCTAssertEqual(sut.index, 1)
        XCTAssertEqual(sut.currentPhoto.id, "2")
    }
    
    func testDidTapFavouriteAddsPhotoWhenNotFavourite() {
        let photos = [makePhoto(id: "1", isFavourite: false)]
        let sut = DetailViewModel(photos: photos, index: 0, favouritesRepository: mockRepository)
        
        sut.didTapFavourite()
        
        XCTAssertTrue(sut.currentPhoto.isFavourite)
        XCTAssertTrue(sut.photos[0].isFavourite)
        XCTAssertEqual(mockRepository.addedPhotos.map(\.id), ["1"])
    }
    
    func testDidTapFavouriteRemovesPhotoWhenAlreadyFavourite() {
        let photos = [makePhoto(id: "1", isFavourite: true)]
        let sut = DetailViewModel(photos: photos, index: 0, favouritesRepository: mockRepository)
        
        sut.didTapFavourite()
        
        XCTAssertFalse(sut.currentPhoto.isFavourite)
        XCTAssertFalse(sut.photos[0].isFavourite)
        XCTAssertEqual(mockRepository.removedIDs, ["1"])
    }
    
    func testDidTapFavouriteRollsBackOnError() {
        mockRepository.errorToThrow = NSError(domain: "TestError", code: -1)
        let photos = [makePhoto(id: "1", isFavourite: false)]
        let sut = DetailViewModel(photos: photos, index: 0, favouritesRepository: mockRepository)
        
        sut.didTapFavourite()
        
        XCTAssertFalse(sut.currentPhoto.isFavourite)
        XCTAssertFalse(sut.photos[0].isFavourite)
    }
    
    private func makePhoto(id: String, isFavourite: Bool = false) -> Photo {
        Photo(
            id: id,
            title: "Photo \(id)",
            description: nil,
            thumbURL: nil,
            imageURL: nil,
            width: 100,
            height: 100,
            isFavourite: isFavourite
        )
    }
}
