//
//  FeedLoader.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 9/3/23.
//

import Foundation

enum LoadFeedResult {
	case success([FeedItem])
	case error(Error)
}

protocol FeedLoader {
	func load(completion: @escaping (LoadFeedResult) -> Void)
}


