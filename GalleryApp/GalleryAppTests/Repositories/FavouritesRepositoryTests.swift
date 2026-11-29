//
//  FavouritesRepositoryTests.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
@testable import GalleryApp
import XCTest

final class FavouritesRepositoryTests: XCTestCase {
    
    private var coreDataStack: CoreDataStack!
    private var sut: FavouritesRepository!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        coreDataStack = CoreDataStack(inMemory: true)
        sut = FavouritesRepository(viewContext: coreDataStack.viewContext)
        cancellables = []
    }
    
    override func tearDown() {
        cancellables = nil
        sut = nil
        coreDataStack = nil
        super.tearDown()
    }
    
    func testAddAndLoadPhoto() throws {
        let photo = makePhoto(id: "1", title: "Sunset")
        
        try sut.add(photo: photo)
        let loaded = try sut.load()
        
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.id, "1")
        XCTAssertEqual(loaded.first?.title, "Sunset")
        XCTAssertEqual(loaded.first?.isFavourite, true)
    }
    
    func testAddDuplicateIDDoesNotCreateDuplicateRecords() throws {
        let first = makePhoto(id: "same-id", title: "Original")
        let duplicate = makePhoto(id: "same-id", title: "Updated")
        
        try sut.add(photo: first)
        try sut.add(photo: duplicate)
        let loaded = try sut.load()
        
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.title, "Updated")
    }
    
    func testRemovePhotoDeletesFromStore() throws {
        let first = makePhoto(id: "1", title: "First")
        let second = makePhoto(id: "2", title: "Second")
        try sut.add(photo: first)
        try sut.add(photo: second)
        
        try sut.remove(id: "1")
        let loaded = try sut.load()
        
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.id, "2")
    }
    
    func testPublisherEmitsUpdatesOnAddAndRemove() throws {
        var receivedBatches: [[Photo]] = []
        sut.publisher
            .sink { receivedBatches.append($0) }
            .store(in: &cancellables)
        
        let photo = makePhoto(id: "1", title: "Mountain")
        try sut.add(photo: photo)
        try sut.remove(id: "1")
        
        XCTAssertEqual(receivedBatches.count, 3)
        XCTAssertTrue(receivedBatches[0].isEmpty)
        XCTAssertEqual(receivedBatches[1].map(\.id), ["1"])
        XCTAssertTrue(receivedBatches[2].isEmpty)
    }
    
    private func makePhoto(id: String, title: String) -> Photo {
        Photo(
            id: id,
            title: title,
            description: "Description",
            thumbURL: URL(string: "https://example.com/thumb.jpg"),
            imageURL: URL(string: "https://example.com/regular.jpg"),
            width: 800,
            height: 600,
            isFavourite: false
        )
    }
}
