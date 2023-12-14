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
		var receivedError: Error?
		var retrievalError = self.anyNSError()
		let exp = expectation(description: "Wait for load completion")
		sut.load { result in
			switch result {
				case let .failure(error):
					receivedError = error
				default:
					XCTFail("Expected failure, got \(result) instead")
			}
			exp.fulfill()
		}
		store.completeRetrieval(with: retrievalError)
		wait(for: [exp], timeout: 1.0)
		XCTAssertEqual(receivedError as NSError?, retrievalError)
	}
	
	func test_load_deliversNoImagesOnEmptyCache() {
		let (sut, store) = self.makeSUT()
		var receivedImages: [FeedImage]?
		let exp = expectation(description: "Wait for load completion")
		
		sut.load { result in
			switch result {
				case let .success(images):
					receivedImages = images
				default:
					XCTFail("Expected success, got \(result) instead.")
			}
			exp.fulfill()
		}
		store.completeRetrievalWithEmptyCache()
		wait(for: [exp], timeout: 1.0)
		
		XCTAssertEqual(receivedImages, [])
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
}
