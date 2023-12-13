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
	
	// MARK: - Helpers
	
	private func makeSUT(currentDate: @escaping (() -> Date) = Date.init, file: StaticString = #file, line: UInt = #line) -> (sut: LocalFeedLoader, store: FeedStoreSpy) {
		let store = FeedStoreSpy()
		let sut = LocalFeedLoader(store: store, currentDate: currentDate)
		trackForMemoryLeaks(store, file: file, line: line)
		trackForMemoryLeaks(sut, file: file, line: line)
		
		return (sut, store)
	}
	
	private class FeedStoreSpy: FeedStore {
		private var deletionCompletions: [DeletionCompletion] = []
		
		private var insertionCompletions: [(NSError?) -> Void] = []
		enum ReceivedMessage: Equatable {
			case deleteCacheFeed
			case insert([LocalFeedImage], Date)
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
		
		func insert(_ items: [LocalFeedImage ], timestamp: Date, completion: @escaping InsertionCompletion) {
			self.insertionCompletions.append(completion)
			self.receivedMessages.append(.insert(items, timestamp))
		}
	}
}
