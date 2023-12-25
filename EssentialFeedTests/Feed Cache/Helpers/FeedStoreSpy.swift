//
//  FeedStoreSpy.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 12/13/23.
//

import Foundation
import EssentialFeed

class FeedStoreSpy {
	private var deletionCompletions: [DeletionCompletion] = []
	private var insertionCompletions: [(NSError?) -> Void] = []
	private var retrievalCompletions: [(RetrievedCachedFeedResult) -> Void] = []

	enum ReceivedMessage: Equatable {
		case deleteCacheFeed
		case insert([LocalFeedImage], Date)
		case retrieve
	}
	
	private(set) var receivedMessages = [ReceivedMessage]()
	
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
	
	func completeRetrieval(with error: NSError, at index: Int = 0) {
		self.retrievalCompletions[index](.failure(error))
	}
	
	func completeRetrievalWithEmptyCache(at index: Int = 0) {
		self.retrievalCompletions[index](.empty)
	}
	
	func completeRetrieval(with feed: [LocalFeedImage], timestamp: Date, at index: Int = 0) {
		self.retrievalCompletions[index](.found(feed: feed, timestamp: timestamp))
	}
}

// MARK: - Feed Store Conformance

extension FeedStoreSpy: FeedStore {
	func deleteCachedFeed(completion: @escaping DeletionCompletion) {
		self.receivedMessages.append(.deleteCacheFeed)
		deletionCompletions.append(completion)
	}
	
	func insert(_ items: [LocalFeedImage ], timestamp: Date, completion: @escaping InsertionCompletion) {
		self.insertionCompletions.append(completion)
		self.receivedMessages.append(.insert(items, timestamp))
	}
	
	func retrieve(completion: @escaping RetrievalCompletion) {
		self.retrievalCompletions.append(completion)
		self.receivedMessages.append(.retrieve)
	}
}
