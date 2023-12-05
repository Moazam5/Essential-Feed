//
//  LocalFeedItem.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 12/5/23.
//

import Foundation

/// NOTE:  By separating the Local Feed Item and FeedItem, we allow them to change at their own pace. This is important for decentralization, we can develop thing in parallel. This is called DTO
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

