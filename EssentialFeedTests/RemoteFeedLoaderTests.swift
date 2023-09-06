//
//  RemoteFeedLoaderTests.swift
//  EssentialFeedTests
//
//  Created by Moazam Abass Mir on 9/3/23.
//

import XCTest

class RemoteFeedLoader {
	let client: HTTPClient
	let url: URL
	 
	init(url: URL, client: HTTPClient) {
		self.url = url
		self.client = client
	}
	
	func load() {
		client.get(from: self.url)
	}
}

protocol HTTPClient {
	func get(from url: URL)
}


final class RemoteFeedLoaderTests: XCTestCase {
	
	func test_init_doesNotRequestDataFromURL() {
		let (_, client) = self.makeSUT()
		
		XCTAssertNil(client.requestedURL)
	}
	
	func test_load_requestsDataFromURL() {
		// Arrange
		let url =  URL(string:"https://a-given-url.com")!
		let (sut, client) = makeSUT(from: url)
		
		// Assert
		sut.load()
		
		// Act
		XCTAssertEqual(url, client.requestedURL)
	}
	
	// MAR: - Helpers
	func makeSUT(from url: URL = URL(string:"https://a-given-url.com")!) -> (sut: RemoteFeedLoader, client: HTTPClientSpy) {
		let client = HTTPClientSpy()
		let sut = RemoteFeedLoader(url: url, client: client)
		return (sut, client)
	}
	
	class HTTPClientSpy: HTTPClient {
		var requestedURL: URL?
		
		func get(from url: URL) {
			self.requestedURL = url
		}
	}

}
