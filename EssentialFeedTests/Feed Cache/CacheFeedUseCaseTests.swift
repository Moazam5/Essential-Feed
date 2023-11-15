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
	
	func save(_ items: [FeedItem]) {
		self.store.deleteCachedFeed { [unowned self] error in
			if error == nil {
				self.store.insert(items, timestamp: self.currentDate() )
			}
		}
	}
}

class FeedStore {
	var deleteCacheFeedCallCount = 0
	var insertCallCount = 0
	typealias DeletionCompletion = (NSError?) -> ()
	private var deletionCompletions: [DeletionCompletion] = []
	
	var insertions = [(items: [FeedItem], timestamp: Date)]()

	func deleteCachedFeed(completion: @escaping DeletionCompletion) {
		self.deleteCacheFeedCallCount += 1
		deletionCompletions.append(completion)
	}
	
	func completeDeletion(with error: NSError, at index: Int = 0) {
		self.deletionCompletions[index](error)
	}
	
	func completeDeletionSuccessfully(at index: Int = 0) {
		self.deletionCompletions[index](nil)
	}
	
	func insert(_ items: [FeedItem], timestamp: Date) {
		self.insertCallCount += 1
		self.insertions.append((items, timestamp))
	}
}

class CacheFeedUseCaseTests: XCTestCase {

	func test_init_doesNotDeleteCacheUponCreation() {
		let store = FeedStore()
		let _ = LocalFeedLoader(store: store, currentDate: Date.init)
		
		XCTAssertEqual(store.deleteCacheFeedCallCount, 0)
	}
	
	func test_save_requestCacheDeletion() {
		let (sut, store) = self.makeSUT()
		let items = [createUniqueItem(), createUniqueItem()]
		
		sut.save(items)
		
		XCTAssertEqual(store.deleteCacheFeedCallCount, 1)
	}
	
	func test_save_doesNotRequestCacheInsertionOnDeletionError() {
		let (sut, store) = self.makeSUT()
		let items = [createUniqueItem(), createUniqueItem()]
		let deletionError = self.anyNSError()
		sut.save(items)
		store.completeDeletion(with: deletionError)
		
		XCTAssertEqual(store.insertCallCount, 0)
	}
	
	func test_save_requestsNewCacheInsertionOnSuccessfulDeletion() {
		let (sut, store) = self.makeSUT()
		let items = [createUniqueItem(), createUniqueItem()]

		sut.save(items)
		store.completeDeletionSuccessfully()
		
		XCTAssertEqual(store.insertCallCount, 1)
	}
	
	func test_save_requestsNewCacheInsertionWithTimestampsOnSuccessfulDeletion() {
		let timestamp = Date()
		let (sut, store) = self.makeSUT(currentDate: { timestamp })
		let items = [createUniqueItem(), createUniqueItem()]

		sut.save(items)
		store.completeDeletionSuccessfully()
		
		XCTAssertEqual(store.insertions.count, 1)
		XCTAssertEqual(store.insertions.first?.items, items)
		XCTAssertEqual(store.insertions.first?.timestamp, timestamp)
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
