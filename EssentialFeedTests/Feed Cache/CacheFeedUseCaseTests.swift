//
//  CacheFeedUseCaseTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 11/15/23.
//

import XCTest
import EssentialFeed

class LocalFeedLoader {
	private let store: FeedStore
	private let currentDate: (() -> Date)
	
	init(store: FeedStore, currentDate: @escaping (() -> Date)) {
		self.store = store
		self.currentDate = currentDate
	}
	
	func save(_ items: [FeedItem], completion: @escaping (Error?) -> Void) {
		self.store.deleteCachedFeed { [weak self] error in
			guard let self = self else {
				return
			}
			if let cacheDeletionError = error {
				completion(cacheDeletionError)
			} else {
				self.cache(items, with: completion)
			}
		}
	}
	
	private func cache(_ items: [FeedItem], with completion: @escaping (Error?) -> ()) {
		self.store.insert(items, timestamp: self.currentDate()) { [weak self] error in
			guard let self = self else {
				return
			}
			completion(error)
		}
	}
}

protocol FeedStore {
	typealias DeletionCompletion = (NSError?) -> ()
	typealias InsertionCompletion = (NSError?) -> Void
	
	func deleteCachedFeed(completion: @escaping DeletionCompletion)
	func insert(_ items: [FeedItem], timestamp: Date, completion: @escaping InsertionCompletion)
}

class CacheFeedUseCaseTests: XCTestCase {
	
	func test_init_doesNotMessageStoreUponCreation() {
		let (_, store) = self.makeSUT()
		
		XCTAssertEqual(store.receivedMessages.count, 0)
	}
	
	func test_save_requestCacheDeletion() {
		let (sut, store) = self.makeSUT()
		let items = [createUniqueItem(), createUniqueItem()]
		
		sut.save(items) { _ in }
		
		XCTAssertEqual(store.receivedMessages, [.deleteCacheFeed])
	}
	
	func test_save_doesNotRequestCacheInsertionOnDeletionError() {
		let (sut, store) = self.makeSUT()
		let items = [createUniqueItem(), createUniqueItem()]
		let deletionError = self.anyNSError()
		sut.save(items) { _ in }
		store.completeDeletion(with: deletionError)
		
		XCTAssertEqual(store.receivedMessages, [.deleteCacheFeed])
	}
	
	func test_save_requestsNewCacheInsertionWithTimestampsOnSuccessfulDeletion() {
		let timestamp = Date()
		let (sut, store) = self.makeSUT(currentDate: { timestamp })
		let items = [createUniqueItem(), createUniqueItem()]
		
		sut.save(items) { _ in }
		store.completeDeletionSuccessfully()
		
		XCTAssertEqual(store.receivedMessages, [.deleteCacheFeed, .insert(items, timestamp)])
	}
	
	func test_save_failsOnDeletionError() {
		let (sut, store) = self.makeSUT()
		let deletionError = self.anyNSError()
		
		expect(sut, toCompleteWithError: deletionError) {
			store.completeDeletion(with: deletionError)
			
		}
	}
	
	func test_save_failsOnInsertionError() {
		let (sut, store) = self.makeSUT()
		let insertionError = self.anyNSError()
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
		var store = FeedStoreSpy()
		var sut: LocalFeedLoader? = LocalFeedLoader(store: store, currentDate: Date.init)
		
		var receivedResults = [Error?]()
		sut?.save([createUniqueItem()], completion: { error in
			receivedResults.append(error)
		})
		sut = nil
		store.completeDeletion(with: anyNSError())
		
		XCTAssertTrue(receivedResults.isEmpty)
	}
	
	func test_save_DoesNotDeliverInsertionErrorAfterSUTInstanceHasBeenDeallocated() {
		var store = FeedStoreSpy()
		var sut: LocalFeedLoader? = LocalFeedLoader(store: store, currentDate: Date.init)
		
		var receivedResults = [Error?]()
		sut?.save([createUniqueItem()], completion: { error in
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
		sut.save([createUniqueItem()]) { error in
			receivedError = error
			exp.fulfill()
		}
		
		action()
		wait(for: [exp], timeout: 1.0)
		XCTAssertEqual(expectedError, receivedError as? NSError, file: file, line: line)
	}
	
	private func createUniqueItem() -> FeedItem {
		return FeedItem(id: UUID(), description: "any", location: "any", imageURL: anyURL())
	}
	
	private func anyURL() -> URL {
		return URL(string: "https://any-url.com")!
	}
	
	private func anyNSError() -> NSError {
		NSError(domain: "Any Error", code: 0)
	}
	
	private class FeedStoreSpy: FeedStore {
		private var deletionCompletions: [DeletionCompletion] = []
		
		private var insertionCompletions: [(NSError?) -> Void] = []
		enum ReceivedMessage: Equatable {
			case deleteCacheFeed
			case insert([FeedItem], Date)
		}
		
		private(set) var receivedMessages = [ReceivedMessage]()
		
		func deleteCachedFeed(completion: @escaping DeletionCompletion) {
			self.receivedMessages.append(.deleteCacheFeed)
			deletionCompletions.append(completion)
		}
		
		func completeDeletion(with error: NSError, at index: Int = 0) {
			self.deletionCompletions[index](error)
		}
		
		func completeDeletionSuccessfully(at index: Int = 0) {
			self.deletionCompletions[index](nil)
		}
		
		func completeInsertion(with error: NSError, at index: Int = 0) {
			self.insertionCompletions[index](error)
		}
		
		func completeInsertionSuccessfully(at index: Int = 0) {
			self.insertionCompletions[index](nil)
		}
		
		func insert(_ items: [FeedItem], timestamp: Date, completion: @escaping InsertionCompletion) {
			self.insertionCompletions.append(completion)
			self.receivedMessages.append(.insert(items, timestamp))
		}
	}
}
