//
//  CacheFeedUseCaseTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 11/15/23.
//

import XCTest
import EssentialFeed

class CacheFeedUseCaseTests: XCTestCase {
	
	func test_init_doesNotMessageStoreUponCreation() {
		let (_, store) = self.makeSUT()
		
		XCTAssertEqual(store.receivedMessages.count, 0)
	}
	
	func test_save_requestCacheDeletion() {
		let (sut, store) = self.makeSUT()
		
		sut.save(uniqueImageFeed().models  ) { _ in }
		
		XCTAssertEqual(store.receivedMessages, [.deleteCacheFeed])
	}
	
	func test_save_doesNotRequestCacheInsertionOnDeletionError() {
		let (sut, store) = self.makeSUT()
		let deletionError = anyNSError()
		sut.save(uniqueImageFeed().models) { _ in }
		store.completeDeletion(with: deletionError)
		
		XCTAssertEqual(store.receivedMessages, [.deleteCacheFeed])
	}
	
	func test_save_requestsNewCacheInsertionWithTimestampsOnSuccessfulDeletion() {
		let timestamp = Date()
		let (sut, store) = self.makeSUT(currentDate: { timestamp })
		let feed = uniqueImageFeed()
		
		sut.save(feed.models) { _ in }
		store.completeDeletionSuccessfully()
		
		XCTAssertEqual(store.receivedMessages, [.deleteCacheFeed, .insert(feed.local , timestamp)])
	}
	
	func test_save_failsOnDeletionError() {
		let (sut, store) = self.makeSUT()
		let deletionError = anyNSError()
		
		expect(sut, toCompleteWithError: deletionError) {
			store.completeDeletion(with: deletionError)
		}
	}
	
	func test_save_failsOnInsertionError() {
		let (sut, store) = self.makeSUT()
		let insertionError = anyNSError()
		expect(sut, toCompleteWithError: insertionError) {
			store.completeDeletionSuccessfully()
			store.completeInsertion(with: insertionError)
		}
	}
	
	func test_save_succeedsOnSuccessfulCacheInsertions() {
		let (sut, store) = self.makeSUT()
		
		expect(sut, toCompleteWithError: nil) {
			store.completeDeletionSuccessfully()
			store.completeInsertionSuccessfully()
		}
	}
	
	func test_save_DoesNotDeliverDeletionErrorAfterSUTInstanceHasBeenDeallocated() {
		let store = FeedStoreSpy()
		var sut: LocalFeedLoader? = LocalFeedLoader(store: store, currentDate: Date.init)
		
		var receivedResults = [LocalFeedLoader.SaveResult]()
		sut?.save(uniqueImageFeed().models, completion: { error in
			receivedResults.append(error)
		})
		sut = nil
		store.completeDeletion(with: anyNSError())
		
		XCTAssertTrue(receivedResults.isEmpty)
	}
	
	func test_save_DoesNotDeliverInsertionErrorAfterSUTInstanceHasBeenDeallocated() {
		let store = FeedStoreSpy()
		var sut: LocalFeedLoader? = LocalFeedLoader(store: store, currentDate: Date.init)
		
		var receivedResults = [LocalFeedLoader.SaveResult]()
		sut?.save(uniqueImageFeed().models, completion: { error in
			receivedResults.append(error)
		})
		store.completeDeletionSuccessfully()
		sut = nil
		store.completeInsertion(with: anyNSError())
		XCTAssertTrue(receivedResults.isEmpty)
	}
	
	// MARK: - Helpers
	
	private func makeSUT(currentDate: @escaping (() -> Date) = Date.init, file: StaticString = #file, line: UInt = #line) -> (sut: LocalFeedLoader, store: FeedStoreSpy) {
		let store = FeedStoreSpy()
		let sut = LocalFeedLoader(store: store, currentDate: currentDate)
		trackForMemoryLeaks(store, file: file, line: line)
		trackForMemoryLeaks(sut, file: file, line: line)
		
		return (sut, store)
	}
	
	private func expect(_ sut: LocalFeedLoader, toCompleteWithError expectedError: NSError?, when action: () -> Void, file: StaticString = #file, line: UInt = #line) {
		let exp = expectation(description: "Wait for save to complete")
		var receivedError: Error?
		sut.save(uniqueImageFeed().models) { error in
			receivedError = error
			exp.fulfill()
		}
		
		action()
		wait(for: [exp], timeout: 1.0)
		XCTAssertEqual(expectedError, receivedError as? NSError, file: file, line: line)
	}
}
