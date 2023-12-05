//
//  FeedLoader.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 9/3/23.
//

import Foundation

public enum LoadFeedResult {
	case success([FeedImage])
	case failure(Error)
}

public protocol FeedLoader {
	func load(completion: @escaping (LoadFeedResult) -> Void)
}
