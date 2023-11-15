//
//  CacheFeedUseCaseTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 11/15/23.
//

import XCTest

class FeedStore {
	var deleteCacheFeedCallCount = 0
}

class LocalFeedLoader {
	
	init(store: FeedStore) {
		
	}
}
class CacheFeedUseCaseTests: XCTestCase {

	func test_init_doesNotDeleteCacheUponCreation() {
		let store = FeedStore()
		let _ = LocalFeedLoader(store: store)
		
		XCTAssertEqual(store.deleteCacheFeedCallCount, 0)
	}
}
