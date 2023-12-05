//
//  FeedStore.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 11/22/23.
//

import Foundation

public protocol FeedStore {
	typealias DeletionCompletion = (NSError?) -> ()
	typealias InsertionCompletion = (NSError?) -> Void
	
	func deleteCachedFeed(completion: @escaping DeletionCompletion)
	func insert(_ items: [LocalFeedItem], timestamp: Date, completion: @escaping InsertionCompletion)
}

public struct LocalFeedItem: Equatable {
	public let id: UUID
	public let description: String?
	public let location: String?
	public let imageURL: URL
	
	public init(id: UUID, description: String?, location: String?, imageURL: URL) {
		self.id = id
		self.description = description
		self.location = location
		self.imageURL = imageURL
	}
}

// By separating the Local Feed Item and FeedItem, we allow them to change at their own pace. This is important for decentralization, we can develop thing in parallel. This is called DTO
