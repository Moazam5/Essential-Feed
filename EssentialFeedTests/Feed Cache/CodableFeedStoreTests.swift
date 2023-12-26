//
//  CodableFeedStoreTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 12/26/23.
//

import XCTest
import EssentialFeed

class CodableFeedStore {
	func retrieve(completion: @escaping FeedStore.RetrievalCompletion) {
		completion(.empty)
	}
}
class CodableFeedStoreTests: XCTestCase {

	func test_retrieve_deliversEmptyOnEmptyCache() {
		let sut = CodableFeedStore()
		let exp = expectation(description: "wait for cache retrieval")
		sut.retrieve { result in
			switch result {
				case .empty:
					break
				default:
					XCTFail("Expected empty result, got \(result) instead")
			}
			exp.fulfill()
		}
		wait(for: [exp], timeout: 1.0)
	}
}
