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
		
		self.expect(sut, toCompleteWithError: .connectivity) {
			let clientError = NSError(domain: "Test", code: 0)
			client.complete(with: clientError)
		}
	}
	
	func test_load_deliversErrorOnNon200HTTPResponse() {
		// Arrange Given
		let (sut, client) = self.makeSUT()
		
		// Act When
		let statusCodes = [199, 201, 300, 400, 500]
		// Assert Then
		for (index, statusCode) in statusCodes.enumerated() {
			self.expect(sut, toCompleteWithError: .invalidData) {
				client.complete(withStatusCode: statusCode, at: index)
				
			}
		}
	}
	
	func test_load_deliversErrorOn200HTTPResponseWithInvalidJSON() {
		let (sut, client) = self.makeSUT()
		
		self.expect(sut, toCompleteWithError: .invalidData) {
			let invalidJSON = Data("Invalid JSON".utf8)
			client.complete(withStatusCode: 200, data: invalidJSON)
		}
	}
	
	func test_load_deliversNoItemsOn200HTTPResponseWithEmptyJSONList() {
		let (sut, client) = self.makeSUT()
		
		var capturedResults = [RemoteFeedLoader.Result]()
		sut.load(completion: { capturedResults.append($0) })
		
		let emptyListJSON = Data("{\"items\": []}".utf8)
		client.complete(withStatusCode: 200, data: emptyListJSON)
		
		XCTAssertEqual(capturedResults, [.success([])])
		
	}
	
	// MARK: - Helpers
	
	func makeSUT(from url: URL = URL(string:"https://a-given-url.com")!) -> (sut: RemoteFeedLoader, client: HTTPClientSpy) {
		let client = HTTPClientSpy()
		let sut = RemoteFeedLoader(url: url, client: client)
		return (sut, client)
	}
	
	private func expect(_ sut: RemoteFeedLoader, toCompleteWithError error: RemoteFeedLoader.Error, when action: () -> Void, file: StaticString = #file, line: UInt = #line) {
		var capturedResults = [RemoteFeedLoader.Result]()
		sut.load(completion: { capturedResults.append($0) })
		
		action()
		
		XCTAssertEqual(capturedResults, [.failure(error)], file: file, line: line)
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
