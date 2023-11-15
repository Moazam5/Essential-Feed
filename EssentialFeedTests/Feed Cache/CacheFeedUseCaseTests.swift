//
//  CacheFeedUseCaseTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 11/15/23.
//

import XCTest
import EssentialFeed

class LocalFeedLoader {
	let store: FeedStore
	init(store: FeedStore) {
		self.store = store
	}
	
	func save(_ items: [FeedItem]) {
		self.store.deleteCachedFeed { [unowned self] error in
			if error == nil {
				self.store.insert(items)
			}
		}
	}
}

class FeedStore {
	var deleteCacheFeedCallCount = 0
	var insertCallCount = 0
	typealias DeletionCompletion = (NSError?) -> ()
	private var deletionCompletions: [DeletionCompletion] = []
	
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
	
	func insert(_ items: [FeedItem]) {
		self.insertCallCount += 1
	}
}

class CacheFeedUseCaseTests: XCTestCase {

	func test_init_doesNotDeleteCacheUponCreation() {
		let store = FeedStore()
		let _ = LocalFeedLoader(store: store)
		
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
	// MARK: - Helpers
	
	private func makeSUT(file: StaticString = #file, line: UInt = #line) -> (sut: LocalFeedLoader, store: FeedStore) {
		let store = FeedStore()
		let sut = LocalFeedLoader(store: store)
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
