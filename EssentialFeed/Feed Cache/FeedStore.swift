//
//  FeedStore.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 11/22/23.
//

import Foundation

public enum RetrievedCachedFeedResult {
	case empty
	case found(feed: [LocalFeedImage], timestamp: Date)
	case failure(Error)
}

public protocol FeedStore {
	typealias DeletionCompletion = (NSError?) -> ()
	typealias InsertionCompletion = (NSError?) -> Void
	typealias RetrievalCompletion = (RetrievedCachedFeedResult) -> Void

	func deleteCachedFeed(completion: @escaping DeletionCompletion)
	func insert(_ feed: [LocalFeedImage], timestamp: Date, completion: @escaping InsertionCompletion)
	func retrieve(completion: @escaping RetrievalCompletion)
}
