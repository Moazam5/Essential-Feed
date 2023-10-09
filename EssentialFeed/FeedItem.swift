//
//  FeedItem.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 9/3/23.
//

import Foundation

public struct FeedItem: Equatable {
	let id: UUID
	let description: String?
	let location: String
	let imageURL: URL
}
