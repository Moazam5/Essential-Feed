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
		sut.load { _ in }
		
		// Assert
		XCTAssertEqual([url], client.requestedURLs)
	}
	
	func test_loadTwice_requestsDataFromURLTwice() {
		let url =  URL(string:"https://a-given-url.com")!
		let (sut, client) = makeSUT(from: url)
		
		sut.load { _ in }
		sut.load { _ in }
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
	
	func test_load_deliversErrorOnNon200HTTPResponse() {
		// Arrange Given
		let (sut, client) = self.makeSUT()
		
		var completion = [RemoteFeedLoader.Error]()
		
		let invalidJSON = Data("Invalid JSON".utf8)
		// Act When
		sut.load(completion: {  completion.append($0)} )
		client.complete(withStatusCode: 200, data: invalidJSON)
		
		XCTAssertEqual(completion, [.invalidData])
		
		
	}
	
	func test_load_deliversErrorOn200HTTPResponseWithInvalidJSON() {
		// Arrange Given
		let (sut, client) = self.makeSUT()
		
		// Act When
		let statusCodes = [199, 201, 300, 400, 500]
		// Assert Then
		for (index, statusCode) in statusCodes.enumerated() {
			var capturedError = [RemoteFeedLoader.Error]()
			sut.load(completion: { capturedError.append($0)})
			client.complete(withStatusCode: statusCode, at: index)
			XCTAssertEqual(capturedError, [.invalidData])
		}
	}
	// MARK: - Helpers
	
	func makeSUT(from url: URL = URL(string:"https://a-given-url.com")!) -> (sut: RemoteFeedLoader, client: HTTPClientSpy) {
		let client = HTTPClientSpy()
		let sut = RemoteFeedLoader(url: url, client: client)
		return (sut, client)
	}
	
	class HTTPClientSpy: HTTPClient {
		var messages = [(url: URL, completion: (HTTPClientResult) -> Void)]()
		
		var requestedURLs: [URL] {
			return self.messages.map { $0.url }
		}
		
		func get(from url: URL, completion: @escaping (HTTPClientResult) -> Void) {
			self.messages.append((url, completion))
		}
		
		func complete(with error: Error, at index: Int = 0) {
			self.messages[index].completion(.failure(error))
		}
		
		func complete(withStatusCode code: Int, data: Data = Data(), at index: Int = 0) {
			let url = self.requestedURLs[index]
			let httpResponse = HTTPURLResponse(url: url, statusCode: code, httpVersion: nil, headerFields: nil)!
			self.messages[index].completion(.success(data, httpResponse))
		}
	}

}
