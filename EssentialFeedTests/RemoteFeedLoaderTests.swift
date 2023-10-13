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
		
		self.expect(sut, toCompleteWith: .failure(.connectivity)) {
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
			self.expect(sut, toCompleteWith: .failure(.invalidData)) {
				client.complete(withStatusCode: statusCode, at: index)
				
			}
		}
	}
	
	func test_load_deliversErrorOn200HTTPResponseWithInvalidJSON() {
		let (sut, client) = self.makeSUT()
		
		self.expect(sut, toCompleteWith: .failure(.invalidData)) {
			let invalidJSON = Data("Invalid JSON".utf8)
			client.complete(withStatusCode: 200, data: invalidJSON)
		}
	}
	
	func test_load_deliversNoItemsOn200HTTPResponseWithEmptyJSONList() {
		let (sut, client) = self.makeSUT()
		
		self.expect(sut, toCompleteWith: .success([])) {
			let emptyListJSON = Data("{\"items\": []}".utf8)
			client.complete(withStatusCode: 200, data: emptyListJSON)
		}
	}
	
	func test_load_deliversItemsOn200HTTPResponseWithJSONItems() {
		let (sut, client) = self.makeSUT()
		
		let item1 = FeedItem(id: UUID(), 
							 description: nil,
							 location: nil,
							 imageURL: URL(string: "https://a-url.com")!)
		
		let item2 = FeedItem(id: UUID(),
							 description: "a description",
							 location: "a location",
							 imageURL: URL(string: "https://a-url.com")!)
		
		let item1JSON = [
			"id": item1.id.uuidString,
			"image": item1.imageURL.absoluteString
		]
		
		let item2JSON = [
			"id": item2.id.uuidString,
			"description": item2.description,
			"location": item2.location,
			"image": item2.imageURL.absoluteString
		]
		
		let itemsJSON = ["items": [item1JSON, item2JSON]]
		
		self.expect(sut, toCompleteWith: .success([item1, item2])) {
			let json = try! JSONSerialization.data(withJSONObject: itemsJSON)
			client.complete(withStatusCode: 200, data: json)
		}
	}
	// MARK: - Helpers
	
	func makeSUT(from url: URL = URL(string:"https://a-given-url.com")!) -> (sut: RemoteFeedLoader, client: HTTPClientSpy) {
		let client = HTTPClientSpy()
		let sut = RemoteFeedLoader(url: url, client: client)
		return (sut, client)
	}
	
	private func expect(_ sut: RemoteFeedLoader, toCompleteWith result: RemoteFeedLoader.Result, when action: () -> Void, file: StaticString = #file, line: UInt = #line) {
		var capturedResults = [RemoteFeedLoader.Result]()
		sut.load(completion: { capturedResults.append($0) })
		
		action()
		
		XCTAssertEqual(capturedResults, [result], file: file, line: line)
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
