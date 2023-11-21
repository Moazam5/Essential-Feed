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
		self.store.deleteCachedFeed { [unowned self] error in
			if error == nil {
				self.store.insert(items, timestamp: self.currentDate(), completion: completion)
			} else {
				completion(error)
			}
		}
	}
}

class FeedStore {
	typealias DeletionCompletion = (NSError?) -> ()
	private var deletionCompletions: [DeletionCompletion] = []
	 
	typealias InsertionCompletion = (NSError?) -> Void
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

class CacheFeedUseCaseTests: XCTestCase {

	func test_init_doesNotMessageStoreUponCreation() {
		let store = FeedStore()
		let _ = LocalFeedLoader(store: store, currentDate: Date.init)
		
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
		let items = [createUniqueItem(), createUniqueItem()]
		let deletionError = self.anyNSError()
		var receivedError: Error?
		let exp = expectation(description: "Wait for save to complete")
		sut.save(items) { error in
			receivedError = error
			exp.fulfill()
		}
		
		store.completeDeletion(with: deletionError)
		wait(for: [exp], timeout: 1.0)
		XCTAssertEqual(deletionError, receivedError as? NSError)
	}
	
	func test_save_failsOnInsertionError() {
		let (sut, store) = self.makeSUT()
		let items = [createUniqueItem(), createUniqueItem()]
		let insertionError = self.anyNSError()
		var receivedError: Error?
		let exp = expectation(description: "Wait for save to complete")
		sut.save(items) { error in
			receivedError = error
			exp.fulfill()
		}
		
		store.completeDeletionSuccessfully()
		store.completeInsertion(with: insertionError)
		wait(for: [exp], timeout: 1.0)
		XCTAssertEqual(insertionError, receivedError as? NSError)
	}
	
	func test_save_succeedsOnSuccessfulCacheInsertions() {
		let (sut, store) = self.makeSUT()
		let items = [createUniqueItem(), createUniqueItem()]
		let exp = expectation(description: "Wait for save to complete")
		var receivedError: Error?
		sut.save(items) { error in
			receivedError = error
			exp.fulfill()
		}
		
		store.completeDeletionSuccessfully()
		store.completeInsertionSuccessfully()
		wait(for: [exp], timeout: 1.0)
		XCTAssertEqual(nil, receivedError as? NSError)
	}
	// MARK: - Helpers
	
	private func makeSUT(currentDate: @escaping (() -> Date) = Date.init, file: StaticString = #file, line: UInt = #line) -> (sut: LocalFeedLoader, store: FeedStore) {
		let store = FeedStore()
		let sut = LocalFeedLoader(store: store, currentDate: currentDate)
		trackForMemoryLeaks(store, file: file, line: line)
		trackForMemoryLeaks(sut, file: file, line: line)

		return (sut, store)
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
}
