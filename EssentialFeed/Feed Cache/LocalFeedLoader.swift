//
//  LocalFeedLoader.swift
//  EssentialFeed
//
//  Created by Moazam Abass Mir on 11/22/23.
//

import Foundation

public final class LocalFeedLoader {
	private let store: FeedStore
	private let currentDate: (() -> Date)
	
	public init(store: FeedStore, currentDate: @escaping (() -> Date)) {
		self.store = store
		self.currentDate = currentDate
	}
	
	public func save(_ items: [FeedItem], completion: @escaping (Error?) -> Void) {
		self.store.deleteCachedFeed { [weak self] error in
			guard let self = self else {
				return
			}
			if let cacheDeletionError = error {
				completion(cacheDeletionError)
			} else {
				self.cache(items, with: completion)
			}
		}
	}
	
	private func cache(_ items: [FeedItem], with completion: @escaping (Error?) -> ()) {
		self.store.insert(items, timestamp: self.currentDate()) { [weak self] error in
			guard let self = self else {
				return
			}
			completion(error)
		}
	}
}

public protocol FeedStore {
	typealias DeletionCompletion = (NSError?) -> ()
	typealias InsertionCompletion = (NSError?) -> Void
	
	func deleteCachedFeed(completion: @escaping DeletionCompletion)
	func insert(_ items: [FeedItem], timestamp: Date, completion: @escaping InsertionCompletion)
}
