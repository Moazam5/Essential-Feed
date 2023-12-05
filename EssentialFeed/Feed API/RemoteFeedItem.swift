//
//  RemoteFeedItem.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 12/5/23.
//

import Foundation

// Model for API
internal struct RemoteFeedItem: Decodable {
	internal let id: UUID
	internal let description: String?
	internal let location: String?
	internal let image: URL
}
