//
//  LoadFeedFromCacheUseCaseTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 12/13/23.
//

import XCTest
import EssentialFeed

class LoadFeedFromCacheUseCaseTests: XCTestCase {
	
	func test_init_doesNotMessageStoreUponCreation() {
		let (_, store) = self.makeSUT()
		XCTAssertEqual(store.receivedMessages, [])
	}
	
	func test_load_requestsCacheRetrieval() {
		let (sut, store) = self.makeSUT()
		sut.load { _ in }
		XCTAssertEqual(store.receivedMessages, [.retrieve])
	}
	
	func test_load_failsOnRetrievalError() {
		let (sut, store) = self.makeSUT()
		var retrievalError = self.anyNSError()
		
		expect(sut, toCompleteWith: .failure(retrievalError)) {
			store.completeRetrieval(with: retrievalError)
		}
	}
	
	func test_load_deliversNoImagesOnEmptyCache() {
		let (sut, store) = self.makeSUT()
		expect(sut, toCompleteWith: .success([])) {
			store.completeRetrievalWithEmptyCache()
		}
	}
	
	func test_load_deliversCachedImagesOnLessThanSevenDayOldCache() {
		let feed = self.uniqueImageFeed()
		let fixedCurrentDate = Date()
		let lessThanSevenDayOldTimestamp = fixedCurrentDate.adding(days: -7).adding(seconds: 1)
		let (sut, store) = self.makeSUT { fixedCurrentDate }

		expect(sut, toCompleteWith: .success(feed.models)) {
			store.completeRetrieval(with: feed.local, timestamp: lessThanSevenDayOldTimestamp)
		}
	}
	
	func test_load_deliversNoImagesOnSevenDayOldCache() {
		let feed = self.uniqueImageFeed()
		let fixedCurrentDate = Date()
		let lessThanSevenDayOldTimestamp = fixedCurrentDate.adding(days: -7)
		let (sut, store) = self.makeSUT { fixedCurrentDate }

		expect(sut, toCompleteWith: .success([])) {
			store.completeRetrieval(with: feed.local, timestamp: lessThanSevenDayOldTimestamp)
		}
	}
	
	func test_load_deliversNoImagesOnMoreThanSevenDayOldCache() {
		let feed = self.uniqueImageFeed()
		let fixedCurrentDate = Date()
		let lessThanSevenDayOldTimestamp = fixedCurrentDate.adding(days: -7).adding(seconds: -1)
		let (sut, store) = self.makeSUT { fixedCurrentDate }

		expect(sut, toCompleteWith: .success([])) {
			store.completeRetrieval(with: feed.local, timestamp: lessThanSevenDayOldTimestamp)
		}
	}
	
	func test_load_deletesCacheOnRetrievalError() {
		let (sut, store) = self.makeSUT()
		
		sut.load(completion: { _ in })
		store.completeRetrieval(with: self.anyNSError())
		
		XCTAssertEqual(store.receivedMessages, [.retrieve, .deleteCacheFeed])
	}
	
	func test_load_doesNotDeleteCacheOnEmptyCache() {
		let (sut, store) = self.makeSUT()
		
		sut.load(completion: { _ in })
		store.completeRetrievalWithEmptyCache()
		
		XCTAssertEqual(store.receivedMessages, [.retrieve])
	}
	
	func test_load_doesNotDeleteCacheOnLessThanSevenDaysOldCache() {
		let (sut, store) = self.makeSUT()
		let feed = self.uniqueImageFeed()
		let fixedCurrentDate = Date()
		let lessThanSevenDayOldTimestamp = fixedCurrentDate.adding(days: -7).adding(seconds: 1)
		
		sut.load(completion: { _ in })
		store.completeRetrieval(with: feed.local, timestamp: lessThanSevenDayOldTimestamp)
		
		XCTAssertEqual(store.receivedMessages, [.retrieve])
	}
	
	func test_load_deletesCacheOnSevenDaysOldCache() {
		let (sut, store) = self.makeSUT()
		let feed = self.uniqueImageFeed()
		let fixedCurrentDate = Date()
		let lessThanSevenDayOldTimestamp = fixedCurrentDate.adding(days: -7)
		
		sut.load(completion: { _ in })
		store.completeRetrieval(with: feed.local, timestamp: lessThanSevenDayOldTimestamp)
		
		XCTAssertEqual(store.receivedMessages, [.retrieve, .deleteCacheFeed])
	}
	
	func test_load_deletesCacheOnMoreThanSevenDaysOldCache() {
		let (sut, store) = self.makeSUT()
		let feed = self.uniqueImageFeed()
		let fixedCurrentDate = Date()
		let lessThanSevenDayOldTimestamp = fixedCurrentDate.adding(days: -7).adding(seconds: -1)
		
		sut.load(completion: { _ in })
		store.completeRetrieval(with: feed.local, timestamp: lessThanSevenDayOldTimestamp)
		
		XCTAssertEqual(store.receivedMessages, [.retrieve, .deleteCacheFeed])
	}
	
	func test_load_doesNotDeliverResultAfterSUTInstanceHasBeenDeallocated() {
		let store =  FeedStoreSpy()
		var sut: LocalFeedLoader? = LocalFeedLoader(store: store, currentDate: Date.init)
		var receivedResults = [LocalFeedLoader.LoadResult]()
		sut?.load { receivedResults.append($0) }
		sut = nil
		store.completeRetrievalWithEmptyCache()
		XCTAssertEqual(store.receivedMessages, [])
	}
	
	// MARK: - Helpers
	
	private func makeSUT(currentDate: @escaping (() -> Date) = Date.init, file: StaticString = #file, line: UInt = #line) -> (sut: LocalFeedLoader, store: FeedStoreSpy) {
		let store = FeedStoreSpy()
		let sut = LocalFeedLoader(store: store, currentDate: currentDate)
		trackForMemoryLeaks(store, file: file, line: line)
		trackForMemoryLeaks(sut, file: file, line: line)
		
		return (sut, store)
	}
	
	private func anyNSError() -> NSError {
		NSError(domain: "Any Error", code: 0)
	}
	
	private func uniqueImageFeed() -> (models: [FeedImage], local: [LocalFeedImage]) {
		let items = [uniqueImage(), uniqueImage()]
		let localItems = items.map { LocalFeedImage(id: $0.id, description: $0.description, location: $0.location, url: $0.url) }
		return (items, localItems)
	}
	
	private func uniqueImage() -> FeedImage {
		return FeedImage(id: UUID(), description: "any", location: "any", url: anyURL())
	}
	
	private func anyURL() -> URL {
		return URL(string: "https://any-url.com")!
	}
	
	private func expect(_ sut: LocalFeedLoader, toCompleteWith expectedResult: LocalFeedLoader.LoadResult, when action: () -> Void, file: StaticString = #file, line: UInt = #line) {
		let exp = expectation(description: "Wait for load completion")
		
		sut.load { receivedResult in
			switch (receivedResult, expectedResult) {
			case let (.success(receivedImages), .success(expectedImages)):
				XCTAssertEqual(receivedImages, expectedImages, file: file, line: line)
			case let (.failure(receivedError as NSError), .failure(expectedError as NSError)):
				XCTAssertEqual(receivedError, expectedError, file: file, line: line)
			default:
				XCTFail("Expected \(expectedResult), got \(receivedResult) instead", file: file, line: line)
			}
			exp.fulfill()
		}
		action()
		wait(for: [exp], timeout: 1.0)
	}
}

// MARK: - Date Extensions
private extension Date {
	func adding(days: Int) -> Date {
		return Calendar(identifier: .gregorian).date(byAdding: .day, value: days, to: self)!
	}
	
	func adding(seconds: TimeInterval) -> Date {
		return self + seconds
	}
}
