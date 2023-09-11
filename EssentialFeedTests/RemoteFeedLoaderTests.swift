//
//  RemoteFeedLoaderTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 9/3/23.
//

import XCTest
import EssentialFeed


final class RemoteFeedLoaderTests: XCTestCase {
	
	func test_init_doesNotRequestDataFromURL() {
		let (_, client) = self.makeSUT()
		
		XCTAssertTrue(client.requestedURLs.isEmpty)
	}
	
	func test_load_requestsDataFromURL() {
		// Arrange
		let url =  URL(string:"https://a-given-url.com")!
		let (sut, client) = makeSUT(from: url)
		
		// Act
		sut.load()
		
		// Assert
		XCTAssertEqual([url], client.requestedURLs)
	}
	
	func test_loadTwice_requestsDataFromURLTwice() {
		let url =  URL(string:"https://a-given-url.com")!
		let (sut, client) = makeSUT(from: url)
		
		sut.load()
		sut.load()
		XCTAssertEqual(client.requestedURLs, [url, url])
	}
	
	func test_load_deliversErrorOnClientError() {
		// Arrange
		let (sut, client) = self.makeSUT()
		var completions = [(RemoteFeedLoader.Error)]()
		
		// Act
		sut.load { completions.append($0) }
		
		let clientError = NSError(domain: "Test", code: 0)
		client.complete(with: clientError)

		// Assert
		XCTAssertEqual(completions, [.connectivity])
	}
	
	// MAR: - Helpers
	func makeSUT(from url: URL = URL(string:"https://a-given-url.com")!) -> (sut: RemoteFeedLoader, client: HTTPClientSpy) {
		let client = HTTPClientSpy()
		let sut = RemoteFeedLoader(url: url, client: client)
		return (sut, client)
	}
	
	class HTTPClientSpy: HTTPClient {
		var requestedURLs = [URL]()
		var completions = [(Error) -> Void]()
		
		func get(from url: URL, completion: @escaping (Error) -> Void) {
			self.completions.append(completion)
			self.requestedURLs.append(url)
		}
		
		func complete(with error: Error, at index: Int = 0) {
			self.completions[index](error)
		}
	}

}
